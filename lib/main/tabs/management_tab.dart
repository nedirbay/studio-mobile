import 'package:flutter/material.dart';
import 'management/users_tab.dart';
import 'management/equipments_tab.dart';
import 'management/order_types_tab.dart';
import 'management/services_tab.dart';

class ManagementTab extends StatelessWidget {
  const ManagementTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          Container(
            color: const Color(0xFF1a1410),
            child: const TabBar(
              indicatorColor: Colors.blue,
              labelColor: Colors.blue,
              unselectedLabelColor: Colors.white60,
              tabs: [
                Tab(icon: Icon(Icons.people), text: 'Ulanyjylar'),
                Tab(icon: Icon(Icons.class_), text: 'Hyzmatlar'),
                Tab(icon: Icon(Icons.camera), text: 'Enjamlar'),
                Tab(icon: Icon(Icons.category), text: 'Sargyt Görnüşleri'),
              ],
            ),
          ),
          const Expanded(
            child: TabBarView(
              children: [
                UsersManagementTab(),
                ServicesManagementTab(),
                EquipmentsManagementTab(),
                OrderTypesManagementTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
