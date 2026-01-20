import 'package:flutter/material.dart';
import 'package:flutter_application_1/register_page.dart';
import 'package:flutter_application_1/widget/input_field.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;

  bool _isLoading = false;

  void login() async {
    String email = emailController.text.trim();
    String password = passController.text.trim();
    setState(() {
      _isLoading = true;
    });

    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
      emailController.clear();
      passController.clear();
    } on AuthApiException catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        backgroundColor: Colors.black45,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
      ),
      body: Center(
        child: SizedBox(
          height: 350,
          width: 300,
          child: Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      "Welcome Back",
                      style: GoogleFonts.lobster(
                        textStyle: const TextStyle(fontSize: 22),
                      ),
                    ),
                    SizedBox(height: 20),

                    InputField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      label: "Email",
                      hint: "Enter your email",
                      icon: Icons.mail,
                      validator: (value) {
                        if (value.isEmpty) {
                          return "Enter a valid email";
                        } else if (!RegExp(
                          r"^[a-z][A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$",
                        ).hasMatch(value)) {
                          return "Invalid Format!!";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 10),

                    InputField(
                      controller: passController,
                      keyboardType: TextInputType.visiblePassword,
                      label: "Password",
                      hint: "Enter your password",
                      icon: Icons.lock,
                      validator: (value) {
                        if (value.isEmpty) {
                          return "Enter a password";
                        }
                        if (value.length < 8) {
                          return "Length must be more than 8";
                        }
                        if (!RegExp(
                          r"^[A-Za-z\d@$!%*?&]{8,}$",
                        ).hasMatch(value)) {
                          return "Invalid Format!!";
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          login();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black45,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text("Login"),
                    ),

                    SizedBox(height: 20),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterPage(),
                          ),
                        );
                      },
                      child: const Text("Don't have an account? Register"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
