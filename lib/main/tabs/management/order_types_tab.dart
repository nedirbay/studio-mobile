import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';
import '../../../models/models.dart';

class OrderTypesManagementTab extends StatefulWidget {
  const OrderTypesManagementTab({super.key});

  @override
  State<OrderTypesManagementTab> createState() =>
      _OrderTypesManagementTabState();
}

class _OrderTypesManagementTabState extends State<OrderTypesManagementTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _orderTypes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrderTypes();
  }

  Future<void> _loadOrderTypes() async {
    final orderTypes = await _dbHelper.getAllOrderTypes();
    setState(() {
      _orderTypes = orderTypes;
      _isLoading = false;
    });
  }

  Future<void> _addOrUpdateOrderType({OrderType? orderType}) async {
    final nameController = TextEditingController(text: orderType?.name);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D2733),
        title: Text(
          orderType == null ? 'Täze Sargyt Görnüşi' : 'Görnüşi Üýtget',
          style: const TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: nameController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            labelText: 'Görnüşiň ady',
            labelStyle: TextStyle(color: Colors.white70),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blue),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ýatyr', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final name = nameController.text.trim();

                if (orderType == null) {
                  await _dbHelper.insertOrderType({'name': name});
                } else {
                  await _dbHelper.updateOrderType(orderType.id!, {
                    'name': name,
                  });
                }
                if (mounted) Navigator.pop(context);
                _loadOrderTypes();
              }
            },
            child: const Text(
              'Ýatda sakla',
              style: TextStyle(color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteOrderType(int id) async {
    await _dbHelper.deleteOrderType(id);
    _loadOrderTypes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrUpdateOrderType(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _orderTypes.isEmpty
          ? const Center(
              child: Text(
                'Sargyt görnüşi ýok',
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _orderTypes.length,
              itemBuilder: (context, index) {
                final type = OrderType.fromMap(_orderTypes[index]);
                return Dismissible(
                  key: Key(type.id.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  confirmDismiss: (direction) async {
                    await _deleteOrderType(type.id!);
                    return false; // _deleteOrderType reload handles update
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: const Color(0xFF2A3441),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () => _addOrUpdateOrderType(orderType: type),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.category, color: Colors.orange),
                      ),
                      title: Text(
                        type.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'ID: ${type.id}',
                        style: const TextStyle(color: Colors.white38),
                      ),
                      trailing: const Icon(
                        Icons.edit,
                        color: Colors.white54,
                        size: 20,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
