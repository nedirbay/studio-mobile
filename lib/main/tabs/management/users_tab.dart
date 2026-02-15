import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../database/database_helper.dart';
import '../../../models/models.dart';

class UsersManagementTab extends StatefulWidget {
  const UsersManagementTab({super.key});

  @override
  State<UsersManagementTab> createState() => _UsersManagementTabState();
}

class _UsersManagementTabState extends State<UsersManagementTab> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _roles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final users = await _dbHelper.getAllUsers();
    final roles = await _dbHelper.getAllRoles();
    setState(() {
      _users = users;
      _roles = roles;
      _isLoading = false;
    });
  }

  Future<void> _addOrUpdateUser({User? user}) async {
    final nameController = TextEditingController(text: user?.name);
    final salaryController = TextEditingController(
      text: user?.salary.toString(),
    );

    // Wezipesi form-dan aýyryldy, şonuň üçin 'Işgär' ýa-da user.role ulanylýar
    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            backgroundColor: const Color(0xFF1D2733),
            title: Text(
              user == null ? 'Täze Ulanyjy' : 'Ulanyjyny Üýtget',
              style: const TextStyle(color: Colors.white),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      labelText: 'Ady',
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
                    controller: salaryController,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Aýlyk',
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
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Ýatyr',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              TextButton(
                onPressed: () async {
                  if (nameController.text.isNotEmpty) {
                    final name = nameController.text.trim();
                    final salary =
                        double.tryParse(salaryController.text.trim()) ?? 0.0;

                    if (user == null) {
                      // 'Işgär' rolyny tapýarys
                      int? workerRoleId;
                      try {
                        final workerRole = _roles.firstWhere(
                          (element) =>
                              (element['name'] as String).toLowerCase() ==
                              'işgär',
                        );
                        workerRoleId = workerRole['id'] as int;
                      } catch (e) {
                        // Fallback ýa-da döretmek (ähtimal däl ýöne ätiýaç üçin)
                        // Eger 'Işgär' ýok bolsa, birinji roly ýa-da täze döredileni alyp bileris
                        workerRoleId = await _dbHelper.insertRole({
                          'name': 'Işgär',
                        });
                        final updatedRoles = await _dbHelper.getAllRoles();
                        if (mounted) {
                          setState(() {
                            _roles = updatedRoles;
                          });
                        }
                      }

                      final token =
                          'user_${DateTime.now().millisecondsSinceEpoch}';
                      await _dbHelper.insertUser({
                        'name': name,
                        'token': token,
                        'role': workerRoleId,
                        'is_active': 1,
                        'salary': salary,
                      });
                    } else {
                      // Bar bolan ulanyjy üçin roly saklaýarys
                      await _dbHelper.updateUser(user.id!, {
                        'name': name,
                        'role': user.role,
                        'salary': salary,
                        'token': user.token,
                        'is_active': user.isActive ? 1 : 0,
                      });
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
          );
        },
      ),
    );
  }

  Future<void> _deleteUser(int id) async {
    await _dbHelper.deleteUser(id);
    _loadData();
  }

  Future<void> _toggleUserStatus(int id, bool currentStatus) async {
    // Diňe statusy üýtgetmek üçin update map döredýäris.
    // Doly userMap ulanmak bolanok sebäbi onda 'role_name' (JOIN-dan gelýän) bar
    // we ol 'users' tablitsasynda ýok.
    await _dbHelper.updateUser(id, {'is_active': !currentStatus ? 1 : 0});
    _loadData();
  }

  Future<void> _copyToken(String token) async {
    await Clipboard.setData(ClipboardData(text: token));
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Token nusgalandy')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addOrUpdateUser(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Theme(
          data: Theme.of(context).copyWith(
            cardColor: const Color(0xFF1D2733),
            dividerColor: Colors.white10,
            dataTableTheme: DataTableThemeData(
              headingTextStyle: const TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
              dataTextStyle: const TextStyle(color: Colors.white70),
            ),
            cardTheme: const CardThemeData(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: Color(0xFF1a1410),
            ),
          ),
          child: PaginatedDataTable(
            rowsPerPage: 10,
            source: _UserDataSource(
              users: _users,
              onToggleStatus: (user) =>
                  _toggleUserStatus(user.id!, user.isActive),
              onCopyToken: (user) => _copyToken(user.token),
              onEdit: (user) => _addOrUpdateUser(user: user),
              onDelete: (id) => _deleteUser(id),
            ),
            columns: const [
              DataColumn(label: Text('Ady')),
              DataColumn(label: Text('Wezipesi')),
              DataColumn(label: Text('Aýlyk')),
              DataColumn(label: Text('Ýagdaýy')),
              DataColumn(label: Text('Amallar')),
            ],
          ),
        ),
      ),
    );
  }
}

class _UserDataSource extends DataTableSource {
  final List<Map<String, dynamic>> users;
  final Function(User) onToggleStatus;
  final Function(User) onCopyToken;
  final Function(User) onEdit;
  final Function(int) onDelete;

  _UserDataSource({
    required this.users,
    required this.onToggleStatus,
    required this.onCopyToken,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  DataRow? getRow(int index) {
    if (index >= users.length) return null;
    final user = User.fromMap(users[index]);

    return DataRow(
      cells: [
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: user.isActive
                    ? Colors.green.shade50
                    : Colors.grey.shade100,
                child: Icon(
                  Icons.person,
                  size: 16,
                  color: user.isActive ? Colors.green : Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              Text(user.name, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
        DataCell(Text(user.roleName ?? '-')),
        DataCell(Text('${user.salary} TMT')),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: user.isActive ? Colors.green.shade50 : Colors.red.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: user.isActive
                    ? Colors.green.shade200
                    : Colors.red.shade200,
              ),
            ),
            child: Text(
              user.isActive ? 'Işjeň' : 'Passiw',
              style: TextStyle(
                color: user.isActive
                    ? Colors.green.shade700
                    : Colors.red.shade700,
                fontSize: 12,
              ),
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.copy, color: Colors.blue, size: 20),
                onPressed: () => onCopyToken(user),
                tooltip: 'Tokeni nusgala',
              ),
              Switch(
                value: user.isActive,
                onChanged: (value) => onToggleStatus(user),
                activeThumbColor: Colors.green,
              ),
              IconButton(
                icon: const Icon(Icons.edit, color: Colors.orange, size: 20),
                onPressed: () => onEdit(user),
                tooltip: 'Üýtget',
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red, size: 20),
                onPressed: () => onDelete(user.id!),
                tooltip: 'Poz',
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => users.length;

  @override
  int get selectedRowCount => 0;
}
