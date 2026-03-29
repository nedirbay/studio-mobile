import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';

import 'package:intl/intl.dart';

class IncomeListTab extends StatefulWidget {
  const IncomeListTab({super.key});

  @override
  State<IncomeListTab> createState() => _IncomeListTabState();
}

class _IncomeListTabState extends State<IncomeListTab> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  double _totalIncome = 0.0;
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'tr',
    symbol: 'TMT',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final orders = await _databaseHelper.getAllOrders();
      double total = 0.0;
      for (var order in orders) {
        total += (order['total_amount'] as num).toDouble();
      }
      if (mounted) {
        setState(() {
          _orders = orders;
          _totalIncome = total;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading income data: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      body: Column(
        children: [
          // Jemi Girdeji
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1D2733),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Jemi Girdeji:',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  _currencyFormat.format(_totalIncome),
                  style: const TextStyle(
                    color: Colors.greenAccent,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _orders.isEmpty
                ? const Center(
                    child: Text(
                      'Heniz girdeji ýok',
                      style: TextStyle(color: Colors.white54),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      final order = _orders[index];
                      final date = DateTime.parse(order['created_at']);
                      final formattedDate = DateFormat(
                        'dd.MM.yyyy HH:mm',
                      ).format(date);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: const Color(0xFF2A3441),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_downward,
                              color: Colors.green,
                            ),
                          ),
                          title: Text(
                            order['customer_name'] ?? 'Näbelli',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            formattedDate,
                            style: const TextStyle(color: Colors.white54),
                          ),
                          trailing: Text(
                            _currencyFormat.format(order['total_amount']),
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
