import 'package:flutter/material.dart';
import '../../../services/auth_service.dart';
import '../../../login_page.dart';

class ChangePasswordPage extends StatefulWidget {
  final Map<String, dynamic> userData;

  const ChangePasswordPage({super.key, required this.userData});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _oldTokenController = TextEditingController();
  final _newTokenController = TextEditingController();
  final _confirmTokenController = TextEditingController();
  bool _isLoading = false;
  final AuthService _authService = AuthService();

  @override
  void dispose() {
    _oldTokenController.dispose();
    _newTokenController.dispose();
    _confirmTokenController.dispose();
    super.dispose();
  }

  Future<void> _changeToken() async {
    if (!_formKey.currentState!.validate()) return;

    if (_oldTokenController.text != widget.userData['token']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Köne token nädogry'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final success = await _authService.changeToken(
      widget.userData['id'],
      _oldTokenController.text,
      _newTokenController.text,
    );

    setState(() {
      _isLoading = false;
    });

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Token üstünlikli çalşyldy. Täzeden giriň.'),
          backgroundColor: Colors.green,
        ),
      );

      // Auto logout
      await _authService.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ýalňyşlyk ýüze çykdy'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1D2733),
      appBar: AppBar(
        title: const Text(
          'Paroly Çalyşmak',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Üns beriň! Token çalşylandan soň, awtomatik ulgamdan çykarsyňyz.',
                style: TextStyle(color: Colors.orange, fontSize: 13),
              ),
              const SizedBox(height: 24),

              _buildTextField(
                controller: _oldTokenController,
                label: 'Köne Token',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Köne tokeni giriziň';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _newTokenController,
                label: 'Täze Token',
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Täze tokeni giriziň';
                  }
                  if (value.length < 5) {
                    return 'Token azyndan 5 harp bolmaly';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              _buildTextField(
                controller: _confirmTokenController,
                label: 'Täze Tokeni Tassyklaň',
                validator: (value) {
                  if (value != _newTokenController.text) {
                    return 'Tokenler gabat gelenok';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _changeToken,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          'Tokeni Çalyş',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          validator: validator,
          obscureText: true,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.vpn_key, color: Colors.white54),
            filled: true,
            fillColor: Colors.white.withOpacity(0.05),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red.shade400),
            ),
          ),
        ),
      ],
    );
  }
}
