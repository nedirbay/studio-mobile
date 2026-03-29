import 'package:flutter/material.dart';
import '../../../database/database_helper.dart';

class OrderDetailsPage extends StatefulWidget {
  final int orderId;

  const OrderDetailsPage({super.key, required this.orderId});

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  Map<String, dynamic>? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrderDetails();
  }

  Future<void> _loadOrderDetails() async {
    final order = await _dbHelper.getOrderWithDetails(widget.orderId);
    if (mounted) {
      setState(() {
        _order = order;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Sargyt Maglumaty')),
        body: const Center(child: Text('Sargyt tapylmady')),
      );
    }

    final order = _order!;

    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          'Sargyt #${order['id']}',
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _buildDetailSection('Müşderi Maglumaty', [
              _buildDetailRow('Ady:', order['customer_name'] ?? ''),
              _buildDetailRow('Tel:', order['customer_phone'] ?? ''),
              _buildDetailRow('Sene:', order['created_at'] ?? ''),
            ]),
            const SizedBox(height: 20),
            _buildDetailSection('Maliýe', [
              _buildDetailRow(
                'Jemi:',
                '${order['total_amount']} TMT',
                valueColor: Colors.white,
              ),
              _buildDetailRow(
                'Tölenen:',
                '${order['paid_amount']} TMT',
                valueColor: Colors.green,
              ),
              _buildDetailRow(
                'Galyndy:',
                '${order['remaining_amount']} TMT',
                valueColor: (order['remaining_amount'] as num) > 0
                    ? Colors.red
                    : Colors.green,
              ),
            ]),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Günler',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (order['days'] != null)
              ...(order['days'] as List).map((day) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${day['date']} - ${day['address']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${day['daily_price']} TMT',
                        style: const TextStyle(color: Colors.blue),
                      ),
                      if (day['equipments'] != null &&
                          (day['equipments'] as List).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            'Enjamlar: ${(day['equipments'] as List).length}',
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildDetailRow(
    String label,
    String value, {
    Color valueColor = Colors.white70,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: TextStyle(color: valueColor)),
        ],
      ),
    );
  }
}
