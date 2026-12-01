import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermojiCircleAvatar.dart';
import 'package:fluttermoji/fluttermojiCustomizer.dart';

class CustomizePage extends StatefulWidget {
  const CustomizePage({super.key});

  @override
  State<CustomizePage> createState() => _CustomizePageState();
}

class _CustomizePageState extends State<CustomizePage> {
  @override
  Widget build(BuildContext context) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;
    final Color lightContainerColor = Theme.of(context).colorScheme.secondaryContainer;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          splashRadius: 25,
          color: primaryColor,
          icon: const Icon(CupertinoIcons.back),
        ),
        title: Text("Avatar-Anpassung", style: Theme.of(context).textTheme.titleMedium),
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          children: [
            Container(
                height: 200,
                width: 200,
                margin: const EdgeInsets.only(top: 40),
                decoration: BoxDecoration(
                    color: containerColor,
                    shape: BoxShape.circle
                ),
                child:
                // svgCode != "0"
                //   ? RandomAvatar(svgCode, height: 50, width: 50)
                //   : ClipOval(
                //       child: Icon(Icons.person, size: 150, color: lightContainerColor),
                //     ),
                ClipOval(
                  child: FluttermojiCircleAvatar(
                    radius: 150,
                    backgroundColor: lightContainerColor,
                  ),
                )
            ),
            Spacer(),
            FluttermojiCustomizer(
              scaffoldHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            Container(
              height: 30,
              color: Colors.white,
            )
            // FluttermojiSaveWidget()
          ],
        ),
      ),
    );
  }
}
