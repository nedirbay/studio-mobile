class Customer {
  final int? id;
  final String name;
  final String phone;
  final String? email;
  final String createdAt;

  Customer({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'created_at': createdAt,
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'],
      name: map['name'],
      phone: map['phone'],
      email: map['email'],
      createdAt: map['created_at'],
    );
  }
}

class Appointment {
  final int? id;
  final int customerId;
  final String date;
  final String time;
  final String serviceType;
  final String status; // 'garaşylýar', 'tassyklandy', 'gutardy', 'ýatyryldy'
  final String? notes;
  final String createdAt;

  // Goşmaça maglumatlar (JOIN-dan)
  final String? customerName;
  final String? customerPhone;

  Appointment({
    this.id,
    required this.customerId,
    required this.date,
    required this.time,
    required this.serviceType,
    required this.status,
    this.notes,
    required this.createdAt,
    this.customerName,
    this.customerPhone,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      'date': date,
      'time': time,
      'service_type': serviceType,
      'status': status,
      'notes': notes,
      'created_at': createdAt,
    };
  }

  factory Appointment.fromMap(Map<String, dynamic> map) {
    return Appointment(
      id: map['id'],
      customerId: map['customer_id'],
      date: map['date'],
      time: map['time'],
      serviceType: map['service_type'],
      status: map['status'],
      notes: map['notes'],
      createdAt: map['created_at'],
      customerName: map['customer_name'],
      customerPhone: map['customer_phone'],
    );
  }
}

class GalleryItem {
  final int? id;
  final String title;
  final String? description;
  final String imagePath;
  final String category; // 'toý', 'portret', 'tebigat', 'başgalar'
  final String createdAt;

  GalleryItem({
    this.id,
    required this.title,
    this.description,
    required this.imagePath,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_path': imagePath,
      'category': category,
      'created_at': createdAt,
    };
  }

  factory GalleryItem.fromMap(Map<String, dynamic> map) {
    return GalleryItem(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      imagePath: map['image_path'],
      category: map['category'],
      createdAt: map['created_at'],
    );
  }
}

class Service {
  final int? id;
  final String name;

  Service({this.id, required this.name});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name};
  }

  factory Service.fromMap(Map<String, dynamic> map) {
    return Service(id: map['id'], name: map['name']);
  }
}

class Role {
  final int? id;
  final String name;

  Role({this.id, required this.name});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name};
  }

  factory Role.fromMap(Map<String, dynamic> map) {
    return Role(id: map['id'], name: map['name']);
  }
}

class User {
  final int? id;
  final String name;
  final String token;
  final int role;
  final bool isActive;
  final double salary;

  // JOIN-dan gelen goşmaça maglumat
  final String? roleName;

  User({
    this.id,
    required this.name,
    required this.token,
    required this.role,
    this.isActive = true,
    this.salary = 0.0,
    this.roleName,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'token': token,
      'role': role,
      'is_active': isActive ? 1 : 0,
      'salary': salary,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      token: map['token'],
      role: map['role'],
      isActive: map['is_active'] == 1,
      salary: (map['salary'] ?? 0.0).toDouble(),
      roleName: map['role_name'],
    );
  }
}

class Equipment {
  final int? id;
  final String name;
  final int count;

  Equipment({this.id, required this.name, required this.count});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'count': count};
  }

  factory Equipment.fromMap(Map<String, dynamic> map) {
    return Equipment(id: map['id'], name: map['name'], count: map['count']);
  }
}

class OrderType {
  final int? id;
  final String name;

  OrderType({this.id, required this.name});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name};
  }

  factory OrderType.fromMap(Map<String, dynamic> map) {
    return OrderType(id: map['id'], name: map['name']);
  }
}

class Expense {
  final int? id;
  final double amount;
  final String date;
  final String description;
  final String createdAt;

  Expense({
    this.id,
    required this.amount,
    required this.date,
    this.description = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'date': date,
      'description': description,
      'created_at': createdAt,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      amount: (map['amount'] ?? 0.0).toDouble(),
      date: map['date'],
      description: map['description'] ?? '',
      createdAt: map['created_at'],
    );
  }
}
