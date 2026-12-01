// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:petrack/database/storage.dart';
import 'package:petrack/pages/TEMPORARY.dart';
import 'package:petrack/pages/login_pages/create_profile_page.dart';
import 'package:petrack/utils/firebase/firebase_services.dart';
import 'package:petrack/utils/images.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({Key? key}) : super(key: key);

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {

  final FirebaseService _firebaseService = FirebaseService();
  final db = FirebaseFirestore.instance;

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmController = TextEditingController();

  bool showPassword = false;
  bool showConfirmPassword = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  void _pushToNextPage() async {
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String confirmPassword = _passwordConfirmController.text.trim();

    if(email.isNotEmpty && password.isNotEmpty && confirmPassword.isNotEmpty) {
      if(password == confirmPassword) {
        userData.email = email;
        userData.password = password;

        Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateProfilePage()));

      } else {
        print("Passwörter stimmen nicht überein!");
      }
    } else {
      print("Ein Textfeld wurde nicht ausgefüllt.");
    }
  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: backgroundColor,
          title: Text("Registrierung", style: Theme.of(context).textTheme.titleMedium),
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            splashRadius: 25,
            icon: Icon(
              CupertinoIcons.back,
              color: Theme.of(context).colorScheme.primary
            ),
          ),
        ),
        body: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            headline,
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text("Erstelle dir einen neuen Account mit deiner Email-Adresse und einem Passwort!\nBeachte, dass dein Passwort mindestens 6 Zeichen lang sein muss.", style: Theme.of(context).textTheme.displayMedium, textAlign: TextAlign.center,),
            ),
            const SizedBox(height: 30),
            emailTextfield(_emailController, context),
            passwordTextfield(_passwordController, context),
            passwordConfirmTextfield(_passwordConfirmController, context),
            const SizedBox(height: 20),
            goOnButton(context),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget goOnButton(BuildContext context) {
    return SizedBox(
      height: 50,
      width: MediaQuery.of(context).size.width - 40,
      child: ElevatedButton(
        onPressed: _pushToNextPage,
        style: ElevatedButton.styleFrom(
          shape: const StadiumBorder()
        ),
        child: Text("Weiter", style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),)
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

  Widget passwordConfirmTextfield(TextEditingController controller, BuildContext context) {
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
        obscureText: !showConfirmPassword,
        enableSuggestions: false,
        autocorrect: false,
        style: Theme.of(context).textTheme.labelMedium,
        decoration: InputDecoration(
          border: InputBorder.none,
          hintText: "Passwort bestätigen",
          hintStyle: Theme.of(context).textTheme.labelMedium,
          suffixIcon: IconButton(
            onPressed: () => setState(() => showConfirmPassword = !showConfirmPassword),
            splashRadius: 20,
            icon: showConfirmPassword
                ? const Icon(CupertinoIcons.eye_slash)
                : const Icon(CupertinoIcons.eye),
          ),
        ),
      ),
    );
  }

}
