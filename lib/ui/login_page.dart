import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/registrasi_page.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/ui/book_page.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/success_dialog.dart';
import 'package:responsi_2_mobile_paket_3_h1d023095/widget/warning_dialog.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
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
                  _inputField(
                    "Email",
                    _emailController,
                    keyboard: TextInputType.emailAddress,
                    validator: (value) =>
                        value!.isEmpty ? "Email harus diisi" : null,
                  ),

                  const SizedBox(height: 16),

                  _inputField(
                    "Password",
                    _passwordController,
                    obscure: true,
                    validator: (value) =>
                        value!.isEmpty ? "Password harus diisi" : null,
                  ),

                  const SizedBox(height: 24),

                  _buttonLogin(),

                  const SizedBox(height: 20),

                  _menuRegistrasi(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 🔹 Reusable Input Widget
  Widget _inputField(
    String label,
    TextEditingController controller, {
    bool obscure = false,
    TextInputType keyboard = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  // 🔹 Tombol Login (Full Width)
  Widget _buttonLogin() {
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
            : const Text("Login"),
      ),
    );
  }

  // 🔹 Proses Login
  Future<void> _submit() async {
    setState(() => _isLoading = true);

    try {
      final supabase = Supabase.instance.client;

      final response = await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Debug response Supabase
      // ignore: avoid_print
      print("LOGIN RESPONSE: $response");

      if (response.user != null) {
        showDialog(
          // ignore: use_build_context_synchronously
          context: context,
          barrierDismissible: false,
          builder: (_) => SuccessDialog(
            description: "Login berhasil, selamat datang!",
            okClick: () {
              Navigator.pop(context);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const BookPage()),
                (route) => false,
              );
            },
          ),
        );
      } else if (response.session == null && response.user == null) {
        // Biasanya jika email verification aktif
        showDialog(
          // ignore: use_build_context_synchronously
          context: context,
          barrierDismissible: false,
          builder: (_) => const WarningDialog(
            description: "Login berhasil tapi perlu verifikasi email",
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
          description: "Login gagal: ${error.message}",
        ),
      );
    } catch (e) {
      // Tangkap error umum
      showDialog(
        // ignore: use_build_context_synchronously
        context: context,
        barrierDismissible: false,
        builder: (_) => WarningDialog(
          description: "Login gagal: $e",
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  // 🔹 Menu ke Registrasi
  Widget _menuRegistrasi() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RegistrasiPage()),
        );
      },
      child: const Text(
        "Belum punya akun? Registrasi",
        style: TextStyle(color: Colors.blue),
      ),
    );
  }
}
