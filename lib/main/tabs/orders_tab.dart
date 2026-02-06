import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import 'package:intl/intl.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1410),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.blue.shade400,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            tabs: const [
              Tab(text: 'Sanaw'),
              Tab(text: 'Hasaba almak'),
              Tab(text: 'Logistika'),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const OrdersListTab(),
          const OrderRegistrationTab(),
          const LogisticsTab(),
        ],
      ),
    );
  }
}

// Tab 0: Orders List
class OrdersListTab extends StatefulWidget {
  const OrdersListTab({super.key});

  @override
  State<OrdersListTab> createState() => _OrdersListTabState();
}

class _OrdersListTabState extends State<OrdersListTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    final orders = await _dbHelper.getAllOrders();
    setState(() {
      _orders = orders;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_orders.isEmpty) {
      return const Center(
        child: Text('Sargyt ýok', style: TextStyle(color: Colors.white54)),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _orders.length,
      itemBuilder: (context, index) {
        final order = _orders[index];
        return Card(
          color: Colors.white.withOpacity(0.05),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            title: Text(
              order['customer_name'],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              '${order['customer_phone']} | ${order['created_at']}',
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${order['total_amount']} TMT',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  order['remaining_amount'] > 0
                      ? 'Bergi: ${order['remaining_amount']}'
                      : 'Tölenen',
                  style: TextStyle(
                    color: order['remaining_amount'] > 0
                        ? Colors.red
                        : Colors.blue,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Tab 1: Order Registration
class OrderRegistrationTab extends StatefulWidget {
  const OrderRegistrationTab({super.key});

  @override
  State<OrderRegistrationTab> createState() => _OrderRegistrationTabState();
}

class _OrderRegistrationTabState extends State<OrderRegistrationTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _paidController = TextEditingController();

  final DatabaseHelper _dbHelper = DatabaseHelper();
  final List<OrderDayData> _days = [];
  double _totalAmount = 0;
  double _remainingAmount = 0;

  @override
  void initState() {
    super.initState();
    _addDay(); // Add one day by default
  }

  void _addDay() {
    setState(() {
      _days.add(
        OrderDayData(
          date: DateTime.now(),
          address: '',
          dailyPrice: 0,
          selectedEquipments: [],
          selectedServices: [],
        ),
      );
    });
  }

  void _calculateFinancials() {
    double total = 0;
    for (var day in _days) {
      total += day.dailyPrice;
    }
    double paid = double.tryParse(_paidController.text) ?? 0;
    setState(() {
      _totalAmount = total;
      _remainingAmount = total - paid;
    });
  }

  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_days.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Iň az bir gün goşuň!')));
      return;
    }

    // Save Order
    final orderId = await _dbHelper.insertOrder({
      'customer_name': _nameController.text,
      'customer_phone': _phoneController.text,
      'total_amount': _totalAmount,
      'paid_amount': double.tryParse(_paidController.text) ?? 0,
      'remaining_amount': _remainingAmount,
      'created_at': DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
    });

    // Save Days and their details
    for (var day in _days) {
      final dayId = await _dbHelper.insertOrderDay({
        'order_id': orderId,
        'date': DateFormat('yyyy-MM-dd').format(day.date),
        'address': day.address,
        'daily_price': day.dailyPrice,
      });

      for (var equip in day.selectedEquipments) {
        await _dbHelper.insertOrderDayEquipment({
          'order_day_id': dayId,
          'equipment_id': equip.id,
          'count': equip.count,
        });
      }

      for (var service in day.selectedServices) {
        await _dbHelper.insertOrderDayService({
          'order_day_id': dayId,
          'service_id': service.id,
          'count': service.count,
        });
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sargyt üstünlikli hasaba alyndy!')),
      );
      // Reset form or navigate
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Müşderi maglumatlary'),
          _buildTextField(_nameController, 'Müşderiniň ady', Icons.person),
          _buildTextField(
            _phoneController,
            'Telefon belgisi',
            Icons.phone,
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionHeader('Sargyt jikme-jiklikleri'),
              IconButton(
                onPressed: _addDay,
                icon: const Icon(Icons.add_circle, color: Colors.blue),
                tooltip: 'Gün goş',
              ),
            ],
          ),

          ..._days.asMap().entries.map(
            (entry) => _buildDayCard(entry.key, entry.value),
          ),

          const SizedBox(height: 24),
          _buildSectionHeader('Maliýe hasabaty'),
          _buildFinancialBox(),

          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              _calculateFinancials();
              _saveOrder();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Sargydy Hasaba Al',
              style: TextStyle(fontSize: 16),
            ),
          ),
          const SizedBox(height: 50),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    Function(String)? onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white54),
          prefixIcon: Icon(icon, color: Colors.blue.shade400),
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) =>
            value == null || value.isEmpty ? 'Girişi dolduruň' : null,
      ),
    );
  }

  Widget _buildDayCard(int index, OrderDayData day) {
    return Card(
      color: Colors.white.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Gün ${index + 1}',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _days.removeAt(index)),
                  icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: day.date,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) setState(() => day.date = date);
              },
              child: _buildInfoRow(
                Icons.calendar_today,
                'Sene:',
                DateFormat('dd.MM.yyyy').format(day.date),
              ),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              TextEditingController(text: day.address)
                ..selection = TextSelection.collapsed(
                  offset: day.address.length,
                ),
              'Salgy (Adres)',
              Icons.location_on,
              onChanged: (val) => day.address = val,
            ),
            _buildTextField(
              (() {
                final text = day.dailyPrice == 0
                    ? ''
                    : day.dailyPrice.toString();
                return TextEditingController(text: text)
                  ..selection = TextSelection.collapsed(offset: text.length);
              })(),
              'Şu gün üçin baha (TMT)',
              Icons.money,
              keyboardType: TextInputType.number,
              onChanged: (val) {
                day.dailyPrice = double.tryParse(val) ?? 0;
                _calculateFinancials();
              },
            ),
            // Equipment/Services buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showSelectionDialog(
                      'Enjamlar',
                      () => _dbHelper.getAllEquipments(),
                      day.selectedEquipments,
                      (items) => setState(() => day.selectedEquipments = items),
                    ),
                    icon: Icon(
                      Icons.camera_alt,
                      size: 16,
                      color: day.selectedEquipments.isNotEmpty
                          ? Colors.blue
                          : Colors.white54,
                    ),
                    label: Text(
                      day.selectedEquipments.isEmpty
                          ? 'Enjamlar'
                          : '${day.selectedEquipments.length} enjam',
                      style: TextStyle(
                        color: day.selectedEquipments.isNotEmpty
                            ? Colors.blue
                            : Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: day.selectedEquipments.isNotEmpty
                            ? Colors.blue
                            : Colors.white24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showSelectionDialog(
                      'Hyzmatlar',
                      () => _dbHelper.getAllServices(),
                      day.selectedServices,
                      (items) => setState(() => day.selectedServices = items),
                    ),
                    icon: Icon(
                      Icons.video_call,
                      size: 16,
                      color: day.selectedServices.isNotEmpty
                          ? Colors.blue
                          : Colors.white54,
                    ),
                    label: Text(
                      day.selectedServices.isEmpty
                          ? 'Hyzmatlar'
                          : '${day.selectedServices.length} hyzmat',
                      style: TextStyle(
                        color: day.selectedServices.isNotEmpty
                            ? Colors.blue
                            : Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: day.selectedServices.isNotEmpty
                            ? Colors.blue
                            : Colors.white24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSelectionDialog(
    String title,
    Future<List<Map<String, dynamic>>> Function() fetchItems,
    List<ItemSelection> selectedItems,
    Function(List<ItemSelection>) onSelected,
  ) async {
    final allItems = await fetchItems();
    if (!mounted) return;

    // Create a local copy of selected items for the dialog
    List<ItemSelection> localSelected = List.from(
      selectedItems.map(
        (e) => ItemSelection(id: e.id, name: e.name, count: e.count),
      ),
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              title: Text(title, style: const TextStyle(color: Colors.white)),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: allItems.length,
                  itemBuilder: (context, index) {
                    final item = allItems[index];
                    final itemId = item['id'];
                    final itemName = item['name'];

                    final existingIndex = localSelected.indexWhere(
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
                                      if (localSelected[existingIndex].count >
                                          1) {
                                        localSelected[existingIndex].count--;
                                      } else {
                                        localSelected.removeAt(existingIndex);
                                      }
                                    });
                                  },
                                ),
                                Text(
                                  '${localSelected[existingIndex].count}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.add,
                                    color: Colors.green,
                                  ),
                                  onPressed: () {
                                    setDialogState(() {
                                      localSelected[existingIndex].count++;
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
                                localSelected.add(
                                  ItemSelection(
                                    id: itemId,
                                    name: itemName,
                                    count: 1,
                                  ),
                                );
                              });
                            },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Bes et',
                    style: TextStyle(color: Colors.white54),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    onSelected(localSelected);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Ýatda sakla',
                    style: TextStyle(color: Colors.blue),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.white54, size: 18),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.white54)),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          _buildValueRow('Jemi töleg:', '$_totalAmount TMT', Colors.white),
          const Divider(color: Colors.white10, height: 24),
          _buildTextField(
            _paidController,
            'Tölenen mukdar',
            Icons.payment,
            keyboardType: TextInputType.number,
            onChanged: (val) => _calculateFinancials(),
          ),
          const SizedBox(height: 8),
          _buildValueRow(
            'Galyndy (Bergi):',
            '$_remainingAmount TMT',
            _remainingAmount > 0 ? Colors.red : Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildValueRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70)),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}

// Data models for the form
class OrderDayData {
  DateTime date;
  String address;
  double dailyPrice;
  List<ItemSelection> selectedEquipments;
  List<ItemSelection> selectedServices;

  OrderDayData({
    required this.date,
    required this.address,
    required this.dailyPrice,
    required this.selectedEquipments,
    required this.selectedServices,
  });
}

class ItemSelection {
  final int id;
  final String name;
  int count;

  ItemSelection({required this.id, required this.name, this.count = 1});
}

// Tab 2: Logistics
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
    final orders = await _dbHelper.getAllOrders();
    setState(() {
      _orders = orders;
      _isLoading = false;
    });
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
          backgroundColor: const Color(0xFF1E1E1E),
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

    // In a real app, you might want to clear old assignments first or use a transaction
    // For now, let's just insert new ones (this is simple, but might lead to duplicates if not careful)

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logistika maglumatlary ýatda saklandy!')),
      );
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
              dropdownColor: const Color(0xFF1E1E1E),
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
                child: const Text('Logistikany Ýatda Sakla'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStaffCard(int index, StaffLogisticsData staff) {
    return Card(
      color: Colors.white.withOpacity(0.05),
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
              backgroundColor: const Color(0xFF1E1E1E),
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

class StaffLogisticsData {
  int? id;
  final int userId;
  final String name;
  List<ItemSelection> equipments;

  StaffLogisticsData({
    this.id,
    required this.userId,
    required this.name,
    required this.equipments,
  });
}
