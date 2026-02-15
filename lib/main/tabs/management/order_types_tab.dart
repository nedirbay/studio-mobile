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
          : SingleChildScrollView(
              child: SizedBox(
                width: double.infinity,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    cardColor: const Color(0xFF1D2733),
                    dividerColor: Colors.white10,
                    dataTableTheme: DataTableThemeData(
                      headingTextStyle: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                      dataTextStyle: const TextStyle(color: Colors.white70),
                    ),
                    cardTheme: const CardThemeData(
                      margin: EdgeInsets.zero,
                      elevation: 0,
                      color: Color(0xFF1a1410),
                    ),
                  ),
                  child: PaginatedDataTable(
                    rowsPerPage: 10,
                    source: _OrderTypeDataSource(
                      orderTypes: _orderTypes,
                      onEdit: (orderType) =>
                          _addOrUpdateOrderType(orderType: orderType),
                      onDelete: (id) => _deleteOrderType(id),
                    ),
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Ady')),
                      DataColumn(label: Text('Amallar')),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _OrderTypeDataSource extends DataTableSource {
  final List<Map<String, dynamic>> orderTypes;
  final Function(OrderType) onEdit;
  final Function(int) onDelete;

  _OrderTypeDataSource({
    required this.orderTypes,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= orderTypes.length) return null;
    final type = OrderType.fromMap(orderTypes[index]);

    return DataRow(
      cells: [
        DataCell(Text(type.id.toString())),
        DataCell(Text(type.name)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                onPressed: () => onEdit(type),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => onDelete(type.id!),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => orderTypes.length;

  @override
  int get selectedRowCount => 0;
}
