import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/database_helper.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  String _filterType = 'daily'; // daily, monthly, yearly
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = true;

  Map<String, dynamic> _stats = {
    'count': 0,
    'total_amount': 0.0,
    'paid_amount': 0.0,
    'remaining_amount': 0.0,
  };

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() => _isLoading = true);

    DateTime start, end;
    if (_filterType == 'daily') {
      start = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      );
      end = start
          .add(const Duration(days: 1))
          .subtract(const Duration(seconds: 1));
    } else if (_filterType == 'monthly') {
      start = DateTime(_selectedDate.year, _selectedDate.month, 1);
      end = DateTime(
        _selectedDate.year,
        _selectedDate.month + 1,
        1,
      ).subtract(const Duration(seconds: 1));
    } else {
      // yearly
      start = DateTime(_selectedDate.year, 1, 1);
      end = DateTime(
        _selectedDate.year + 1,
        1,
        1,
      ).subtract(const Duration(seconds: 1));
    }

    final stats = await _dbHelper.getFinancialStats(
      startDate: start,
      endDate: end,
    );

    if (mounted) {
      setState(() {
        _stats = stats;
        _isLoading = false;
      });
    }
  }

  void _changeDate(int offset) {
    setState(() {
      if (_filterType == 'daily') {
        _selectedDate = _selectedDate.add(Duration(days: offset));
      } else if (_filterType == 'monthly') {
        _selectedDate = DateTime(
          _selectedDate.year,
          _selectedDate.month + offset,
          _selectedDate.day,
        );
      } else {
        _selectedDate = DateTime(
          _selectedDate.year + offset,
          _selectedDate.month,
          _selectedDate.day,
        );
      }
    });
    _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Hasabatlar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildFilterBtn('daily', 'Gün'),
                        _buildFilterBtn('monthly', 'Aý'),
                        _buildFilterBtn('yearly', 'Ýyl'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Date Selector
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeDate(-1),
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.white54,
                      size: 18,
                    ),
                  ),
                  Text(
                    _getFormattedDate(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeDate(1),
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      color: Colors.white54,
                      size: 18,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildSummaryCard(
                            'Jemi Sargyt',
                            _stats['count'].toString(),
                            Icons.shopping_bag_outlined,
                            Colors.blue,
                          ),
                          const SizedBox(height: 16),
                          _buildSummaryCard(
                            'Umumy Möçber',
                            '${_formatMoney(_stats['total_amount'])} TMT',
                            Icons.monetization_on_outlined,
                            Colors.green,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _buildSummaryCard(
                                  'Girdeji',
                                  '${_formatMoney(_stats['paid_amount'])} TMT',
                                  Icons.arrow_circle_down_outlined,
                                  Colors.teal,
                                  isSmall: true,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildSummaryCard(
                                  'Algy',
                                  '${_formatMoney(_stats['remaining_amount'])} TMT',
                                  Icons.pending_actions_outlined,
                                  Colors.orange,
                                  isSmall: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildSummaryCard(
                            'Çykdajylar',
                            '0.00 TMT', // Entäk ýok
                            Icons.money_off_csred_outlined,
                            Colors.red,
                            subtitle: '(Işgär aýlyklary we başgalar)',
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBtn(String type, String label) {
    final isSelected = _filterType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterType = type;
        });
        _loadStats();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.shade600 : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    bool isSmall = false,
    String? subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: isSmall ? 20 : 24),
              ),
              if (!isSmall) Icon(Icons.more_horiz, color: Colors.white24),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              color: Colors.white54,
              fontSize: isSmall ? 14 : 16,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: isSmall ? 20 : 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(color: Colors.white24, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  String _getFormattedDate() {
    if (_filterType == 'daily') {
      return DateFormat('d MMMM yyyy', 'tr').format(_selectedDate);
    } else if (_filterType == 'monthly') {
      return DateFormat('MMMM yyyy', 'tr').format(_selectedDate);
    } else {
      return DateFormat('yyyy', 'tr').format(_selectedDate);
    }
  }

  String _formatMoney(dynamic value) {
    if (value == null) return '0.00';
    return NumberFormat('#,##0.00').format(value);
  }
}
