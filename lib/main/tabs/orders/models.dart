import 'package:flutter/material.dart';

class OrderDayData {
  DateTime date;
  TimeOfDay time;
  String address;
  double dailyPrice;
  List<ItemSelection> selectedEquipments;
  List<ItemSelection> selectedServices;

  // Controllers to maintain cursor state
  late TextEditingController addressController;
  late TextEditingController priceController;

  OrderDayData({
    required this.date,
    required this.time,
    required this.address,
    required this.dailyPrice,
    required this.selectedEquipments,
    required this.selectedServices,
  }) {
    addressController = TextEditingController(text: address);
    priceController = TextEditingController(
      text: dailyPrice == 0 ? '' : dailyPrice.toString(),
    );
  }

  void dispose() {
    addressController.dispose();
    priceController.dispose();
  }
}

class ItemSelection {
  final int id;
  final String name;
  int count;

  ItemSelection({required this.id, required this.name, this.count = 1});
}

class StaffLogisticsData {
  int? id;
  final int userId;
  final String name;
  List<ItemSelection> equipments;

  StaffLogisticsData({
    this.id,
    required this.userId,
    required this.name,
    required this.equipments,
  });
}
