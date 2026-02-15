import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';
import '../../../models/models.dart';

class ServicesManagementTab extends StatefulWidget {
  const ServicesManagementTab({super.key});

  @override
  State<ServicesManagementTab> createState() => _ServicesManagementTabState();
}

class _ServicesManagementTabState extends State<ServicesManagementTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _services = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final services = await _dbHelper.getAllServices();
    setState(() {
      _services = services;
      _isLoading = false;
    });
  }

  Future<void> _addOrUpdateService({Service? service}) async {
    final nameController = TextEditingController(text: service?.name);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D2733),
        title: Text(
          service == null ? 'Täze Hyzmat' : 'Hyzmaty Üýtget',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Hyzmatyň ady',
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
              if (nameController.text.isNotEmpty) {
                final name = nameController.text.trim();

                if (service == null) {
                  await _dbHelper.insertService({'name': name});
                } else {
                  await _dbHelper.updateService(service.id!, {'name': name});
                }
                if (mounted) Navigator.pop(context);
                _loadData();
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

  Future<void> _deleteService(int id) async {
    // Soft delete implementation in DatabaseHelper.deleteService sets is_active = 0
    await _dbHelper.deleteService(id);
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrUpdateService(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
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
                color: Color(0xFF1D2733),
              ),
            ),
            child: PaginatedDataTable(
              rowsPerPage: 10,
              source: _ServiceDataSource(
                services: _services,
                onEdit: (service) => _addOrUpdateService(service: service),
                onDelete: (id) => _deleteService(id),
              ),
              columns: const [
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

class _ServiceDataSource extends DataTableSource {
  final List<Map<String, dynamic>> services;
  final Function(Service) onEdit;
  final Function(int) onDelete;

  _ServiceDataSource({
    required this.services,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= services.length) return null;
    final service = Service.fromMap(services[index]);

    return DataRow(
      cells: [
        DataCell(Text(service.name)),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.orange, size: 20),
                onPressed: () => onEdit(service),
                tooltip: 'Üýtget',
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => onDelete(service.id!),
                tooltip: 'Poz',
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
  int get rowCount => services.length;

  @override
  int get selectedRowCount => 0;
}
