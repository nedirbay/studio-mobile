import 'package:flutter/material.dart';
import 'orders/orders_list_tab.dart';
import 'orders/registration_tab.dart';
import 'orders/logistics_tab.dart';

import 'orders/equipments_tab.dart';

class OrdersTab extends StatefulWidget {
  const OrdersTab({super.key});

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

class _OrdersTabState extends State<OrdersTab>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1410),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(50),
        child: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.blue.shade400,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white54,
            isScrollable: true,
            tabs: const [
              Tab(text: 'Sanaw'),
              Tab(text: 'Hasaba almak'),
              Tab(text: 'Işgär berkitmek'),
              Tab(text: 'Enjamlar'),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          const OrdersListTab(),
          const OrderRegistrationTab(),
          const LogisticsTab(),
          const EquipmentsTab(),
        ],
      ),
    );
  }
}
