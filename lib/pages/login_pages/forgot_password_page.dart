import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:petrack/utils/firebase/firebase_services.dart';

class ForgotPasswordPage extends StatefulWidget {
  String? email;
  ForgotPasswordPage({Key? key, this.email}) : super(key: key);

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {

  final FirebaseService _firestoreService = FirebaseService();
  late final TextEditingController _emailController;
  bool isEmailSent = false;

  @override
  void initState() {
    _emailController = TextEditingController(text: widget.email ?? "");
    super.initState();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void sendEmail() async {
    final Color backgroundColor = Theme.of(context).colorScheme.background;
    String email = _emailController.text.trim();

    _firestoreService.sendPasswordResetEmail(email);

    setState(() {
      isEmailSent = true;
    });

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: backgroundColor,
          content: Text("Eine E-mail wurde an $email versendet.", style: Theme.of(context).textTheme.displayMedium,),
        );
      }
    );
  }

  @override
  Widget build(BuildContext context) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: backgroundColor,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          splashRadius: 25,
          icon: Icon(
            CupertinoIcons.back,
            color: Theme.of(context).colorScheme.primary
          ),
        ),
      ),
      body: isEmailSent
        ? sentScreen()
        : emailScreen()
    );
  }

  Widget emailScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        title("Passwort vergessen?", context),
        displayText("Fordere hier eine Anleitung zum Zurücksetzen deines Passworts an.", context),
        const SizedBox(height: 20),
        emailTextfield(_emailController, context),
        const SizedBox(height: 10),
        actionButton(context, "E-Mail senden", sendEmail)
      ],
    );
  }

  Widget sentScreen() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        title("E-Mail gesendet!", context),
        displayText("Bitte überprüfe dein E-Mail Postfach unter ${_emailController.text.trim()}.", context),
        const SizedBox(height: 40),
        actionButton(context, "Zurück zum Login", () => Navigator.of(context).pop()),
        const SizedBox(height: 40),
        displayText("Keine E-Mail erhalten? Überprüfe deinen Spam-Ordner oder fordere eine neue E-Mail an.", context),
      ],
    );
  }

  Widget title(String text, BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(text, style: Theme.of(context).textTheme.titleLarge),
    );
  }

  Widget displayText(String text, BuildContext context) {
    return Container(
      alignment: Alignment.centerLeft,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(text, style: Theme.of(context).textTheme.displayMedium),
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

  Widget actionButton(BuildContext context, String title, Function()? function) {
    return SizedBox(
      height: 50,
      width: MediaQuery.of(context).size.width - 40,
      child: ElevatedButton(
          onPressed: function,
          style: ElevatedButton.styleFrom(
            shape: const StadiumBorder()
          ),
          child: Text(title, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),)
      ),
    );
  }
}
