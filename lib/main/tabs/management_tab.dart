import 'package:flutter/material.dart';
import 'management/users_tab.dart';
import 'management/equipments_tab.dart';
import 'management/order_types_tab.dart';
import 'management/services_tab.dart';
import 'orders/orders_list_tab.dart';
import 'orders/registration_tab.dart';
import 'orders/logistics_tab.dart';
import 'orders/equipments_tab.dart';
import 'reports/income_list_tab.dart';
import 'reports/expenses_tab.dart';

class ManagementTab extends StatelessWidget {
  const ManagementTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1D2733),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionHeader('Hasabatlar'),
          _buildMenuItem(
            context,
            'Girdejiler',
            Icons.trending_up,
            const IncomeListTab(),
            Colors.green,
          ),
          _buildMenuItem(
            context,
            'Çykdajylar',
            Icons.trending_down,
            const ExpensesTab(),
            Colors.red,
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Sargytlar'),
          _buildMenuItem(
            context,
            'Sargytlaryň sanawy',
            Icons.list,
            const OrdersListTab(),
          ),
          _buildMenuItem(
            context,
            'Sargytlary hasaba almak',
            Icons.add_circle_outline,
            const OrderRegistrationTab(),
          ),
          _buildMenuItem(
            context,
            'Sargyda işgär berkitmek',
            Icons.people_outline,
            const LogisticsTab(),
          ),
          _buildMenuItem(
            context,
            'Berkidilen Enjamlar',
            Icons.assignment,
            const EquipmentsTab(),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader('Dolandyryş'),
          _buildMenuItem(
            context,
            'Ulanyjylar',
            Icons.people,
            const UsersManagementTab(),
          ),
          _buildMenuItem(
            context,
            'Hyzmatlar',
            Icons.class_,
            const ServicesManagementTab(),
          ),
          _buildMenuItem(
            context,
            'Enjamlar',
            Icons.camera,
            const EquipmentsManagementTab(),
          ),
          _buildMenuItem(
            context,
            'Sargyt Görnüşleri',
            Icons.category,
            const OrderTypesManagementTab(),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    String title,
    IconData icon,
    Widget page, [
    Color? iconColor,
  ]) {
    final color = iconColor ?? Colors.blue;

    return Card(
      color: Colors.white.withOpacity(0.05),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => Scaffold(
                backgroundColor: const Color(0xFF1D2733),
                appBar: AppBar(
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  iconTheme: const IconThemeData(color: Colors.white),
                  title: Text(
                    title,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                body: page,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white24,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
