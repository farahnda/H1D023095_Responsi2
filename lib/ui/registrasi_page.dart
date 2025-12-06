import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/success_dialog.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/warning_dialog.dart';

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _RegistrasiPageState createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _konfirmasiController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Registrasi"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  _inputField("Nama", _namaController, validator: (value) {
                    if (value!.length < 3) {
                      return "Nama minimal 3 karakter";
                    }
                    return null;
                  }),

                  const SizedBox(height: 16),

                  _inputField("Email", _emailController,
                      keyboard: TextInputType.emailAddress, validator: (value) {
                    if (value!.isEmpty) return "Email harus diisi";

                    final pattern =
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                    if (!RegExp(pattern).hasMatch(value)) {
                      return "Email tidak valid";
                    }
                    return null;
                  }),

                  const SizedBox(height: 16),

                  _inputField("Password", _passwordController,
                      obscure: true, validator: (value) {
                    if (value!.length < 6) {
                      return "Password minimal 6 karakter";
                    }
                    return null;
                  }),

                  const SizedBox(height: 16),

                  _inputField("Konfirmasi Password", _konfirmasiController,
                      obscure: true, validator: (value) {
                    if (value != _passwordController.text) {
                      return "Konfirmasi password tidak sama";
                    }
                    return null;
                  }),

                  const SizedBox(height: 24),

                  _buttonRegistrasi(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔹 Widget Input Serbaguna
  Widget _inputField(String label, TextEditingController controller,
      {bool obscure = false,
      TextInputType keyboard = TextInputType.text,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  // 🔹 Tombol Registrasi
  Widget _buttonRegistrasi() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading
            ? null
            : () {
                if (_formKey.currentState!.validate()) {
                  _submit();
                }
              },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: _isLoading
            ? const CircularProgressIndicator()
            : const Text("Registrasi"),
      ),
    );
  }

  // 🔹 Proses Registrasi
  Future<void> _submit() async {
    setState(() => _isLoading = true);

    final supabase = Supabase.instance.client;

    try {
      final response = await supabase.auth.signUp(
        email: _emailController.text,
        password: _passwordController.text,
        data: {"name": _namaController.text},
      );

      // ignore: avoid_print
      print("SIGNUP RESPONSE: $response");

      if (response.user != null) {
        showDialog(
          // ignore: use_build_context_synchronously
          context: context,
          barrierDismissible: false,
          builder: (_) => SuccessDialog(
            description: "Registrasi berhasil, silakan login",
            okClick: () => Navigator.pop(context),
          ),
        );
      }
    } on AuthException catch (error) {
      // Tangkap error Supabase spesifik
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => WarningDialog(
          description: "Registrasi gagal: ${error.message}",
        ),
      );
    } catch (e) {
      // Tangkap error umum
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => WarningDialog(
          description: "Registrasi gagal: $e",
        ),
      );
    }

    setState(() => _isLoading = false);
  }
}
