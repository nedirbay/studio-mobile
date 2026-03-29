import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';

class EquipmentsTab extends StatefulWidget {
  const EquipmentsTab({super.key});

  @override
  State<EquipmentsTab> createState() => _EquipmentsTabState();
}

class _EquipmentsTabState extends State<EquipmentsTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _assignments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final data = await _dbHelper.getAssignedEquipments();
    if (mounted) {
      setState(() {
        _assignments = data;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    if (_assignments.isEmpty) {
      return const Center(
        child: Text(
          'Häzirki wagtda berkidilen enjam ýok',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        color: Colors.white.withOpacity(0.05),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Berkidilen Enjamlar',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingTextStyle: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.bold,
                  ),
                  dataTextStyle: const TextStyle(color: Colors.white),
                  columns: const [
                    DataColumn(label: Text('Işgär')),
                    DataColumn(label: Text('Enjam')),
                    DataColumn(label: Text('Sany')),
                    DataColumn(label: Text('Sargyt')),
                  ],
                  rows: _assignments.map((row) {
                    return DataRow(
                      cells: [
                        DataCell(Text(row['staff_name'].toString())),
                        DataCell(Text(row['equipment_name'].toString())),
                        DataCell(Text(row['count'].toString())),
                        DataCell(Text(row['order_name'].toString())),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
