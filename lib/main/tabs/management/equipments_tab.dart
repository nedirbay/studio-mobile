import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';
import '../../../models/models.dart';

class EquipmentsManagementTab extends StatefulWidget {
  const EquipmentsManagementTab({super.key});

  @override
  State<EquipmentsManagementTab> createState() =>
      _EquipmentsManagementTabState();
}

class _EquipmentsManagementTabState extends State<EquipmentsManagementTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _equipments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEquipments();
  }

  Future<void> _loadEquipments() async {
    final equipments = await _dbHelper.getAllEquipments();
    setState(() {
      _equipments = equipments;
      _isLoading = false;
    });
  }

  Future<void> _addOrUpdateEquipment({Equipment? equipment}) async {
    final nameController = TextEditingController(text: equipment?.name);
    final countController = TextEditingController(
      text: equipment?.count.toString(),
    );

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D2733),
        title: Text(
          equipment == null ? 'Täze Enjam' : 'Enjamy Üýtget',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Enjamyň ady',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: countController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Sany',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ýatyr', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  countController.text.isNotEmpty) {
                final name = nameController.text.trim();
                final count = int.tryParse(countController.text.trim()) ?? 0;

                if (equipment == null) {
                  await _dbHelper.insertEquipment({
                    'name': name,
                    'count': count,
                  });
                } else {
                  await _dbHelper.updateEquipment(equipment.id!, {
                    'name': name,
                    'count': count,
                  });
                }
                if (mounted) Navigator.pop(context);
                _loadEquipments();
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

  Future<void> _deleteEquipment(int id) async {
    await _dbHelper.deleteEquipment(id);
    _loadEquipments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrUpdateEquipment(),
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
                    source: _EquipmentDataSource(
                      equipments: _equipments,
                      onEdit: (equipment) =>
                          _addOrUpdateEquipment(equipment: equipment),
                      onDelete: (id) => _deleteEquipment(id),
                    ),
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Ady')),
                      DataColumn(label: Text('Sany')),
                      DataColumn(label: Text('Amallar')),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

class _EquipmentDataSource extends DataTableSource {
  final List<Map<String, dynamic>> equipments;
  final Function(Equipment) onEdit;
  final Function(int) onDelete;

  _EquipmentDataSource({
    required this.equipments,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= equipments.length) return null;
    final equipment = Equipment.fromMap(equipments[index]);

    return DataRow(
      cells: [
        DataCell(Text(equipment.id.toString())),
        DataCell(Text(equipment.name)),
        DataCell(Text(equipment.count.toString())),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.blue, size: 20),
                onPressed: () => onEdit(equipment),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => onDelete(equipment.id!),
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
  int get rowCount => equipments.length;

  @override
  int get selectedRowCount => 0;
}
