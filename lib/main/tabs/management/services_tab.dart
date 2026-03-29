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
      body: _services.isEmpty
          ? const Center(
              child: Text(
                'Hyzmat ýok',
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _services.length,
              itemBuilder: (context, index) {
                final service = Service.fromMap(_services[index]);
                return Dismissible(
                  key: Key(service.id.toString()),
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
                    await _deleteService(service.id!);
                    return false; // _deleteService handles reload
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: const Color(0xFF2A3441),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () => _addOrUpdateService(service: service),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, color: Colors.blue),
                      ),
                      title: Text(
                        service.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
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
