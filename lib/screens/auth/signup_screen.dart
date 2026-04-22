import 'package:flutter/material.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_textfield.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../../services/user_service.dart';
import '../home/main_nav_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;

  final auth = AuthService();
  final userService = UserService();

  void handleSignup() async {
    setState(() => loading = true);

    try {
      final user = await auth.signup(email.text.trim(), password.text.trim());

      if (user != null) {
        final newUser = AppUser(
          uid: user.uid,
          email: user.email!,
          name: name.text.trim(),
        );

        await userService.createUser(newUser);

        // Navigate to Main Navigation Screen after signup
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        title: const Text("Create Account"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 30),

            const Text(
              "Join CloudMoV",
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Create an account to start streaming",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 40),

            AppTextField(
              controller: name,
              label: "Full Name",
            ),
            const SizedBox(height: 20),

            AppTextField(
              controller: email,
              label: "Email",
            ),
            const SizedBox(height: 20),

            AppTextField(
              controller: password,
              label: "Password",
              obscure: true,
            ),

            const SizedBox(height: 30),

            AppButton(
              text: "Create Account",
              loading: loading,
              onTap: handleSignup,
            ),
          ],
        ),
      ),
    );
  }
}
