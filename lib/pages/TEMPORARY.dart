import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:petrack/pages/login_pages/login_page.dart';
import 'package:petrack/pages/pagebuilder.dart';

import '../main.dart';
import '../utils/firebase/firebase_services.dart';
import '../widgets/drawer.dart';

class PageHandler extends StatelessWidget {
  const PageHandler({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if(snapshot.hasData) {
            // return TEMPORARYPAGE();

            return Builder(
              builder: (context) {
                return Scaffold(
                  key: key,
                  drawer: BetterDrawer(controller: controller),
                  body: Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: PageBuilder(
                            controller: controller,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
            // return TEMPORARYPAGE();
          } else {
            return const LoginPage();
          }
        }
      ),
    );
  }
}


class TEMPORARYPAGE extends StatefulWidget {
  TEMPORARYPAGE({Key? key}) : super(key: key);

  @override
  State<TEMPORARYPAGE> createState() => _TEMPORARYPAGEState();
}

class _TEMPORARYPAGEState extends State<TEMPORARYPAGE> {
  final FirebaseService _firebaseService = FirebaseService();
  final user = FirebaseAuth.instance.currentUser;
  dynamic data;

  late bool isLoading = false;

  @override
  void initState() {

    logOut();

    isLoading = true;
    loading();

    getData();

    super.initState();
  }

  void loading() async {
    Future.delayed(const Duration(milliseconds: 200), () {
      setState(() {
        isLoading = false;
      });
    });
  }

  Future<dynamic> getData() async {
    final DocumentReference document = FirebaseFirestore.instance.collection("users").doc(user?.email);

    await document.get().then<dynamic>((DocumentSnapshot snapshot) async {
      setState(() {
        data = snapshot.data();
      });
    });
  }

  void logOut() {
    print("signig out...");
    setState(() {
      FirebaseAuth.instance.signOut();
    });
    // Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("logged in: ${user?.email}"),
              // Text("Name: ${test["userData"]["name"]}"),
              Builder(
                builder: (context) {
                  if(isLoading) {
                    // return CircularProgressIndicator();
                    return SizedBox(height: 10);
                  } else {
                    return Text("Name: ${data["userData"]["name"]}");
                  }
                },
              ),
              ElevatedButton(
                // onPressed: _fetch,
                  onPressed: getData,
                  child: Text("data")
              ),
              ElevatedButton(
                  onPressed: () => logOut(),
                  child: Text("log out")
              ),
            ],
          )
        ),
      ),
    );
  }
}