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
          : _equipments.isEmpty
          ? const Center(
              child: Text('Enjam ýok', style: TextStyle(color: Colors.white54)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _equipments.length,
              itemBuilder: (context, index) {
                final equipment = Equipment.fromMap(_equipments[index]);
                return Dismissible(
                  key: Key(equipment.id.toString()),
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
                    await _deleteEquipment(equipment.id!);
                    return false; // _deleteEquipment reload handles update
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: const Color(0xFF2A3441),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () => _addOrUpdateEquipment(equipment: equipment),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.teal.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.construction,
                          color: Colors.teal,
                        ),
                      ),
                      title: Text(
                        equipment.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'Sany: ${equipment.count}',
                        style: const TextStyle(color: Colors.white54),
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
