import 'package:flutter/material.dart';

import '../../../../database/database_helper.dart';
import '../../../../services/auth_service.dart';

class WorkerManagementTab extends StatefulWidget {
  const WorkerManagementTab({super.key});

  @override
  State<WorkerManagementTab> createState() => _WorkerManagementTabState();
}

class _WorkerManagementTabState extends State<WorkerManagementTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final AuthService _authService = AuthService();
  List<Map<String, dynamic>> _equipmentList = [];
  bool _isLoading = true;
  int? _currentUserId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = await _authService.getCurrentUser();
    if (user != null) {
      _currentUserId = user['id'];
      await _loadEquipment();
    }
    setState(() => _isLoading = false);
  }

  Future<void> _loadEquipment() async {
    if (_currentUserId == null) return;

    final equipment = await _dbHelper.getEquipmentForStaff(_currentUserId!);

    if (mounted) {
      setState(() {
        _equipmentList = equipment;
      });
    }
  }

  Future<void> _updateStatus(int id, {bool isReturn = false}) async {
    final now = DateTime.now().toIso8601String();

    if (isReturn) {
      await _dbHelper.updateStaffEquipmentStatus(id, returnedAt: now);
    } else {
      await _dbHelper.updateStaffEquipmentStatus(id, receivedAt: now);
    }

    _loadEquipment();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_currentUserId == null) {
      return const Center(child: Text('Ulanyjy ýalňyşlygy'));
    }

    if (_equipmentList.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.build_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Enjam ýok',
              style: TextStyle(color: Colors.grey[600], fontSize: 16),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dolandyryş (Enjamlar)'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _equipmentList.length,
          itemBuilder: (context, index) {
            final item = _equipmentList[index];
            final receivedAt = item['received_at'];
            final returnedAt = item['returned_at'];

            final isReceived = receivedAt != null;
            final isReturned = returnedAt != null;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          item['equipment_name'] ?? 'Enjam',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        if (isReturned)
                          const Chip(
                            label: Text(
                              'Tabşyryldy',
                              style: TextStyle(color: Colors.green),
                            ),
                            backgroundColor:
                                Colors.greenAccent, // Light green background
                            visualDensity: VisualDensity.compact,
                          )
                        else if (isReceived)
                          const Chip(
                            label: Text(
                              'Ulanylýar',
                              style: TextStyle(color: Colors.orange),
                            ),
                            backgroundColor:
                                Colors.orangeAccent, // Light orange background
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('Müşderi: ${item['customer_name'] ?? ''}'),
                    const SizedBox(height: 4),
                    Text('Sene: ${item['order_date'] ?? ''}'),
                    const Divider(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: !isReceived
                              ? ElevatedButton(
                                  onPressed: () => _updateStatus(item['id']),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    foregroundColor: Theme.of(
                                      context,
                                    ).colorScheme.onPrimary,
                                  ),
                                  child: const Text('Aldym'),
                                )
                              : OutlinedButton(
                                  onPressed: null,
                                  child: const Text('Alyndy'),
                                ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: isReceived && !isReturned
                              ? ElevatedButton(
                                  onPressed: () =>
                                      _updateStatus(item['id'], isReturn: true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Tabşyrdym'),
                                )
                              : OutlinedButton(
                                  onPressed: null,
                                  child: const Text('Tabşyryldy'),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
