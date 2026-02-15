import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';
import 'package:intl/intl.dart';
import 'models.dart';
import '../../../services/notification_service.dart';

class OrderRegistrationTab extends StatefulWidget {
  final Map<String, dynamic>? orderToEdit;
  const OrderRegistrationTab({super.key, this.orderToEdit});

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
    if (widget.orderToEdit != null) {
      _loadEditingData();
    } else {
      _addDay(); // Add one day by default for new orders
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _paidController.dispose();
    for (var day in _days) {
      day.dispose();
    }
    super.dispose();
  }

  void _loadEditingData() {
    final order = widget.orderToEdit!;
    _nameController.text = order['customer_name'];
    _phoneController.text = order['customer_phone'];
    _paidController.text = order['paid_amount'].toString();
    // derived fields like total/remaining will be calculated.

    if (order['days'] != null) {
      for (var dayData in order['days']) {
        List<ItemSelection> equipments = [];
        if (dayData['equipments'] != null) {
          for (var e in dayData['equipments']) {
            equipments.add(
              ItemSelection(
                id: e['equipment_id'] ?? e['id'],
                name: e['equipment_name'] ?? e['name'],
                count: e['count'],
              ),
            );
          }
        }

        List<ItemSelection> services = [];
        if (dayData['services'] != null) {
          for (var s in dayData['services']) {
            services.add(
              ItemSelection(
                id: s['service_id'] ?? s['id'],
                name: s['service_name'] ?? s['name'],
                count: s['count'],
              ),
            );
          }
        }

        _days.add(
          OrderDayData(
            date: DateTime.tryParse(dayData['date']) ?? DateTime.now(),
            time: dayData['time'] != null
                ? TimeOfDay(
                    hour: int.parse(dayData['time'].split(':')[0]),
                    minute: int.parse(dayData['time'].split(':')[1]),
                  )
                : const TimeOfDay(hour: 12, minute: 0),
            address: dayData['address'],
            dailyPrice: (dayData['daily_price'] as num).toDouble(),
            selectedEquipments: equipments,
            selectedServices: services,
          ),
        );
      }
    }
    _calculateFinancials();
  }

  void _addDay() {
    setState(() {
      _days.add(
        OrderDayData(
          date: DateTime.now(),
          time: TimeOfDay.now(),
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
    int orderId;
    if (widget.orderToEdit != null) {
      // Update existing
      orderId = widget.orderToEdit!['id'];
      await _dbHelper.updateOrder(orderId, {
        'customer_name': _nameController.text,
        'customer_phone': _phoneController.text,
        'total_amount': _totalAmount,
        'paid_amount': double.tryParse(_paidController.text) ?? 0,
        'remaining_amount': _remainingAmount,
      });

      // Delete existing days to rewrite them
      await _dbHelper.deleteOrderDays(orderId);
    } else {
      // Create new
      orderId = await _dbHelper.insertOrder({
        'customer_name': _nameController.text,
        'customer_phone': _phoneController.text,
        'total_amount': _totalAmount,
        'paid_amount': double.tryParse(_paidController.text) ?? 0,
        'remaining_amount': _remainingAmount,
        'created_at': DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
      });
    }

    // Save Days and their details
    for (var day in _days) {
      final dayId = await _dbHelper.insertOrderDay({
        'order_id': orderId,
        'date': DateFormat('yyyy-MM-dd').format(day.date),
        'time': '${day.time.hour}:${day.time.minute}',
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

    // Refresh notification schedules
    await NotificationService().scheduleOrderNotifications();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.orderToEdit != null
                ? 'Sargyt üýtgedildi!'
                : 'Sargyt üstünlikli hasaba alyndy!',
          ),
        ),
      );
      if (widget.orderToEdit != null) {
        Navigator.pop(context, true); // Return success to refresh
      } else {
        // Reset form for new entry
        _nameController.clear();
        _phoneController.clear();
        _paidController.clear();
        setState(() {
          _days.clear();
          _addDay();
          _calculateFinancials();
        });
      }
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
            child: Text(
              widget.orderToEdit != null
                  ? 'Sargydy Ýatda Sakla'
                  : 'Sargydy Hasaba Al',
              style: const TextStyle(fontSize: 16),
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
                  onPressed: () => setState(() {
                    _days[index].dispose();
                    _days.removeAt(index);
                  }),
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
              child: Row(
                children: [
                  Expanded(
                    child: _buildInfoRow(
                      Icons.calendar_today,
                      'Sene:',
                      DateFormat('dd.MM.yyyy').format(day.date),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () async {
                      final time = await showTimePicker(
                        context: context,
                        initialTime: day.time,
                      );
                      if (time != null) setState(() => day.time = time);
                    },
                    child: _buildInfoRow(
                      Icons.access_time,
                      'Wagt:',
                      day.time.format(context),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildTextField(
              day.addressController,
              'Salgy (Adres)',
              Icons.location_on,
              onChanged: (val) => day.address = val,
            ),
            _buildTextField(
              day.priceController,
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
              backgroundColor: const Color(0xFF1D2733),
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
