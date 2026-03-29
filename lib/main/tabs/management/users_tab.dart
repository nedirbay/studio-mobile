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
      body: _users.isEmpty
          ? const Center(
              child: Text(
                'Ulanyjy ýok',
                style: TextStyle(color: Colors.white54),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _users.length,
              itemBuilder: (context, index) {
                final user = User.fromMap(_users[index]);
                return Dismissible(
                  key: Key(user.id.toString()),
                  direction:
                      (user.name.toLowerCase() == 'administrator' ||
                          (user.roleName?.toLowerCase() ?? '') ==
                              'administrator')
                      ? DismissDirection.none
                      : DismissDirection.endToStart,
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
                    await _deleteUser(user.id!);
                    return false; // _deleteUser handles reload
                  },
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: const Color(0xFF2A3441),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () => _addOrUpdateUser(user: user),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: user.isActive
                              ? Colors.green.withOpacity(0.1)
                              : Colors.red.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person,
                          color: user.isActive ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        user.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Wezipesi: ${user.roleName ?? '-'}',
                            style: const TextStyle(color: Colors.white54),
                          ),
                          Text(
                            'Aýlyk: ${user.salary} TMT',
                            style: const TextStyle(color: Colors.white54),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.copy, color: Colors.blue),
                            onPressed: () => _copyToken(user.token),
                            tooltip: 'Tokeni nusgala',
                          ),
                          Switch(
                            value: user.isActive,
                            onChanged: (value) =>
                                _toggleUserStatus(user.id!, user.isActive),
                            activeThumbColor: Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
