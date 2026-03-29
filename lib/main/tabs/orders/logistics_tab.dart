import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';
import 'models.dart';

class LogisticsTab extends StatefulWidget {
  const LogisticsTab({super.key});

  @override
  State<LogisticsTab> createState() => _LogisticsTabState();
}

class _LogisticsTabState extends State<LogisticsTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _orders = [];
  Map<String, dynamic>? _selectedOrder;
  bool _isLoading = true;

  List<StaffLogisticsData> _assignedStaff = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final orders = await _dbHelper.getAllOrders();
      if (mounted) {
        setState(() {
          _orders = orders;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading logistics orders: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loadOrderDetails(int orderId) async {
    final details = await _dbHelper.getOrderWithDetails(orderId);
    if (details != null && mounted) {
      setState(() {
        _selectedOrder = details;
        _assignedStaff = (details['staff'] as List).map((s) {
          return StaffLogisticsData(
            id: s['id'],
            userId: s['user_id'],
            name: s['staff_name'],
            equipments: (s['equipments'] as List).map((e) {
              return ItemSelection(
                id: e['equipment_id'],
                name: e['equipment_name'],
                count: e['count'],
              );
            }).toList(),
          );
        }).toList();
      });
    }
  }

  Future<void> _addStaff() async {
    final users = await _dbHelper.getAllUsers();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1D2733),
          title: const Text('Işgär goş', style: TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  title: Text(
                    user['name'],
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    setState(() {
                      if (!_assignedStaff.any((s) => s.userId == user['id'])) {
                        _assignedStaff.add(
                          StaffLogisticsData(
                            userId: user['id'],
                            name: user['name'],
                            equipments: [],
                          ),
                        );
                      }
                    });
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _saveLogistics() async {
    if (_selectedOrder == null) return;

    final orderId = _selectedOrder!['id'];

    // Clear old assignments to avoid duplicates
    await _dbHelper.deleteOrderStaff(orderId);

    for (var staff in _assignedStaff) {
      // Check if already assigned in DB
      final staffId = await _dbHelper.insertOrderStaff({
        'order_id': orderId,
        'user_id': staff.userId,
      });

      for (var equip in staff.equipments) {
        await _dbHelper.insertOrderStaffEquipment({
          'order_staff_id': staffId,
          'equipment_id': equip.id,
          'count': equip.count,
        });
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Işgärler berkidildi!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sargyt saýlawy:',
            style: TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: DropdownButton<int>(
              isExpanded: true,
              dropdownColor: const Color(0xFF1D2733),
              value: _selectedOrder?['id'],
              hint: const Text(
                'Sargyt saýlaň',
                style: TextStyle(color: Colors.white54),
              ),
              underline: const SizedBox(),
              items: _orders.map((o) {
                return DropdownMenuItem<int>(
                  value: o['id'],
                  child: Text(
                    o['customer_name'],
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) _loadOrderDetails(val);
              },
            ),
          ),

          if (_selectedOrder != null) ...[
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Işgärler we Enjamlar',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: _addStaff,
                  icon: const Icon(Icons.person_add, color: Colors.blue),
                ),
              ],
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _assignedStaff.length,
                itemBuilder: (context, index) {
                  final staff = _assignedStaff[index];
                  return _buildStaffCard(index, staff);
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveLogistics,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade600,
                ),
                child: const Text('Işgärleri Ýatda Sakla'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStaffCard(int index, StaffLogisticsData staff) {
    return Card(
      color: const Color(0xFF2A3441),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  staff.name,
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      setState(() => _assignedStaff.removeAt(index)),
                  icon: const Icon(
                    Icons.remove_circle,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              ],
            ),
            const Divider(color: Colors.white10),
            ...staff.equipments.map(
              (e) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.camera, color: Colors.white54, size: 14),
                    const SizedBox(width: 8),
                    Text(
                      '${e.name} x${e.count}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _showEquipmentSelection(staff),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Enjam berkit', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEquipmentSelection(StaffLogisticsData staff) async {
    final allEquip = await _dbHelper.getAllEquipments();
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1D2733),
              title: Text(
                '${staff.name} üçin enjamlar',
                style: const TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: allEquip.length,
                  itemBuilder: (context, index) {
                    final item = allEquip[index];
                    final itemId = item['id'];
                    final itemName = item['name'];

                    final existingIndex = staff.equipments.indexWhere(
                      (s) => s.id == itemId,
                    );
                    final isSelected = existingIndex != -1;

                    return ListTile(
                      title: Text(
                        itemName,
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing: isSelected
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.remove,
                                    color: Colors.red,
                                  ),
                                  onPressed: () {
                                    setDialogState(() {
                                      setState(() {
                                        if (staff
                                                .equipments[existingIndex]
                                                .count >
                                            1) {
                                          staff
                                              .equipments[existingIndex]
                                              .count--;
                                        } else {
                                          staff.equipments.removeAt(
                                            existingIndex,
                                          );
                                        }
                                      });
                                    });
                                  },
                                ),
                                Text(
                                  '${staff.equipments[existingIndex].count}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add,
                                    color: Colors.green,
                                  ),
                                  onPressed: () {
                                    setDialogState(() {
                                      setState(() {
                                        staff.equipments[existingIndex].count++;
                                      });
                                    });
                                  },
                                ),
                              ],
                            )
                          : const Icon(
                              Icons.add_circle_outline,
                              color: Colors.blue,
                            ),
                      onTap: isSelected
                          ? null
                          : () {
                              setDialogState(() {
                                setState(() {
                                  staff.equipments.add(
                                    ItemSelection(
                                      id: itemId,
                                      name: itemName,
                                      count: 1,
                                    ),
                                  );
                                });
                              });
                            },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
