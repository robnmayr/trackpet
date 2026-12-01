import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:petrack/pages/login_pages/registration_page.dart';
import 'package:petrack/utils/images.dart';

import '../../utils/firebase/firebase_services.dart';
import '../../utils/themes.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({Key? key}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final FirebaseService _firebaseService = FirebaseService();
  final db = FirebaseFirestore.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool showPassword = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void logIn() async {
    String email = _emailController.text;
    String password = _passwordController.text;

    showDialog(
      context: context,
      builder: (context) {
        return const Center(
          child: CircularProgressIndicator(
            strokeWidth: 6,
          ),
        );
      }
    );

    User? user = await _firebaseService.signInWithEmailAndPassword(email, password);

    if(user != null) {
      print("user successfully signed in");
      // _authService.saveUserData();
      // Navigator.push(context, MaterialPageRoute(builder: (context) => TEMPORARYPAGE()));
    } else {
      print("ERROR");
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SizedBox(
            height: 100,
            width: 400,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  child: Text("Willkommen bei", style: Theme.of(context).textTheme.labelMedium, textAlign: TextAlign.center)
                ),
                Positioned(
                    left: 0,
                    right: 0,
                    bottom: 10,
                    child: headline
                ),
              ],
            )
          ),
          const SizedBox(height: 20),
          emailTextfield(_emailController, context),
          passwordTextfield(_passwordController, context),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ForgotPasswordPage(email: _emailController.text.trim(),))),
                  child: Text(
                    "Passwort vergessen?",
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(color: primary),
                  ),
                )
              ],
            ),
          ),
          const SizedBox(height: 20),
          loginButton(context),
          const SizedBox(height: 15),
          registerButton(context),
          const SizedBox(height: 100),

        ],
      ),
    );
  }

  Widget emailTextfield(TextEditingController controller, BuildContext context) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.only(left: 20, right: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(35)
      ),
      child: TextField(
        controller: controller,
        obscureText: false,
        enableSuggestions: false,
        autocorrect: false,
        style: Theme.of(context).textTheme.labelMedium,
        decoration: InputDecoration(
          hintText: "E-Mail",
          hintStyle: Theme.of(context).textTheme.labelMedium,
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget passwordTextfield(TextEditingController controller, BuildContext context) {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      padding: const EdgeInsets.only(left: 20, right: 10),
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(35)
      ),
      child: TextField(
        controller: controller,
        obscureText: !showPassword,
        enableSuggestions: false,
        autocorrect: false,
        style: Theme.of(context).textTheme.labelMedium,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: "Passwort",
          hintStyle: Theme.of(context).textTheme.labelMedium,
          suffixIcon: IconButton(
            onPressed: () => setState(() => showPassword = !showPassword),
            splashRadius: 20,
            icon: showPassword
              ? const Icon(CupertinoIcons.eye_slash)
              : const Icon(CupertinoIcons.eye),
          ),
        ),
      ),
    );
  }

  Widget loginButton(BuildContext context) {
    return SizedBox(
      height: 50,
      width: MediaQuery.of(context).size.width - 40,
      child: ElevatedButton(
          onPressed: logIn,
          style: ElevatedButton.styleFrom(
              shape: const StadiumBorder()
          ),
          child: Text("Anmelden", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),)
      ),
    );
  }

  Widget registerButton(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text("Noch keinen Account? Jetzt ", style: Theme.of(context).textTheme.displayMedium),
        InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegistrationPage())),
          child: Text(
            "Registrieren",
            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: primary),
          ),
        ),
        Text("!", style: Theme.of(context).textTheme.displayMedium)
      ],
    );
  }
}
