import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';

class DatabaseTestPage extends StatefulWidget {
  const DatabaseTestPage({super.key});

  @override
  State<DatabaseTestPage> createState() => _DatabaseTestPageState();
}

class _DatabaseTestPageState extends State<DatabaseTestPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _customers = [];
  List<Map<String, dynamic>> _appointments = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final customers = await _dbHelper.getAllCustomers();
    final appointments = await _dbHelper.getAllAppointments();

    setState(() {
      _customers = customers;
      _appointments = appointments;
    });
  }

  Future<void> _addSampleData() async {
    // Müşderi goşmak
    final customer = Customer(
      name: 'Ahmet Gurbanow',
      phone: '+99361234567',
      email: 'ahmet@example.tm',
      createdAt: DateTime.now().toIso8601String(),
    );

    int customerId = await _dbHelper.insertCustomer(customer.toMap());

    // Duşuşyk goşmak
    final appointment = Appointment(
      customerId: customerId,
      date: DateTime.now()
          .add(const Duration(days: 3))
          .toIso8601String()
          .split('T')[0],
      time: '14:00',
      serviceType: 'Toý suratlary',
      status: 'garaşylýar',
      notes: 'Toý sahypasy üçin surat çekmek',
      createdAt: DateTime.now().toIso8601String(),
    );

    await _dbHelper.insertAppointment(appointment.toMap());

    // Galereýa goşmak
    final galleryItem = GalleryItem(
      title: 'Toý suraty',
      description: 'Gözel toý suratlary',
      imagePath: '/storage/photos/wedding1.jpg',
      category: 'toý',
      createdAt: DateTime.now().toIso8601String(),
    );

    await _dbHelper.insertGalleryItem(galleryItem.toMap());

    // Hyzmat goşmak
    final service = Service(name: 'Toý suratçylygy');

    await _dbHelper.insertService(service.toMap());

    _loadData();

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Maglumatlar goşuldy!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      appBar: AppBar(
        backgroundColor: Colors.black87,
        title: const Text('Database Test'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ElevatedButton(
            onPressed: _addSampleData,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue.shade400,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('Maglumat goş', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 24),

          _buildSection('Müşderiler (${_customers.length})', _customers),
          const SizedBox(height: 16),
          _buildSection('Duşuşyklar (${_appointments.length})', _appointments),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Map<String, dynamic>> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Card(
            color: Colors.white.withOpacity(0.1),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(
                item['name'] ?? item['customer_name'] ?? 'Adsyz',
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                item['phone'] ?? item['date'] ?? '',
                style: TextStyle(color: Colors.white.withOpacity(0.7)),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  if (item.containsKey('customer_id')) {
                    await _dbHelper.deleteAppointment(item['id']);
                  } else {
                    await _dbHelper.deleteCustomer(item['id']);
                  }
                  _loadData();
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
