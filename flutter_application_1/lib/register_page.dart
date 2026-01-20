import 'package:flutter/material.dart';
import 'package:flutter_application_1/login_page.dart';
import 'package:flutter_application_1/widget/input_field.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  static String? registeredEmail;
  static String? registeredPass;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  TextEditingController nameController = TextEditingController();
  TextEditingController remailController = TextEditingController();
  TextEditingController passController = TextEditingController();
  TextEditingController cpassController = TextEditingController();

  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();
  final _supabase = Supabase.instance.client;

  void register() async {
    String name = nameController.text.trim();
    String email = remailController.text.trim();
    String password = passController.text.trim();
    setState(() {
      _isLoading = true;
    });
    try {
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      final user = authResponse.user;
      if (user != null) {
        await _supabase.from('user_info').insert({
          'id': user.id,
          'name': name,
          'email': email,
        });
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Registered")));
      Navigator.push(
        context,
        MaterialPageRoute(builder: (content) => LoginPage()),
      );
    } on AuthApiException catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
    nameController.clear();
    remailController.clear();
    passController.clear();
    cpassController.clear();
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Register"),
        backgroundColor: Colors.black45,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 30.0,
        ),
      ),
      body: Center(
        child: SizedBox(
          height: 500,
          width: 500,
          child: Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text(
                      "Register",
                      style: GoogleFonts.lobster(
                        textStyle: const TextStyle(fontSize: 22),
                      ),
                    ),
                    SizedBox(height: 20),

                    InputField(
                      controller: nameController,
                      keyboardType: TextInputType.text,
                      label: "Name",
                      hint: "Enter Name",
                      icon: Icons.person,
                      validator: (value) {
                        if (value.isEmpty) {
                          return "Field is empty!!";
                        } else if (!RegExp(
                          r"^[A-Z][a-z \.]+(?: [A-Z][a-z]+)*$",
                        ).hasMatch(value)) {
                          return "Invalid Format!!";
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: 10),

                    InputField(
                      controller: remailController,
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
                        if (cpassController.text != passController.text) {
                          return "Passwords doesn't match";
                        }
                        if (!RegExp(
                          r"^[A-Za-z\d@$!%*?&]{8,}$",
                        ).hasMatch(value)) {
                          return "Invalid Format!!";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 10),

                    InputField(
                      controller: cpassController,
                      keyboardType: TextInputType.visiblePassword,
                      label: "Confirm Password",
                      hint: "Confirm Password",
                      icon: Icons.lock,
                      validator: (value) {
                        if (value.isEmpty) {
                          return "Enter a password";
                        }
                        if (value.length < 8) {
                          return "Length must be more than 8";
                        }
                        if (cpassController.text != passController.text) {
                          return "Passwords doesn't match";
                        } else if (!RegExp(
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
                        setState(() {
                          if (_formKey.currentState!.validate()) {
                            register();
                          }
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black45,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? CircularProgressIndicator()
                          : Text("Register"),
                    ),

                    SizedBox(height: 20),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const LoginPage(),
                          ),
                        );
                      },
                      child: const Text("Already have an account? Login"),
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
