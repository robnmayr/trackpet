import 'dart:math';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttermoji/fluttermoji.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../utils/images.dart';
// import 'package:health/health.dart';

class GraveyardPage extends StatefulWidget {
  const GraveyardPage({Key? key}) : super(key: key);

  @override
  State<GraveyardPage> createState() => _GraveyardPageState();
}

class _GraveyardPageState extends State<GraveyardPage> {

  // Map<String, dynamic> trophies = {
  //   "percentages": [
  //     0.4,
  //     0.3,
  //     0.2,
  //     0.8,
  //   ],
  //   "headlines": [
  //     "100l Wasser\ndokumentiert",
  //     "100.000 Schritte\ndokumentiert",
  //     "100 Tage hinter-\neinander einloggen",
  //     "Alle Accessoires\nfreischalten",
  //   ],
  //   "reward": [
  //     120.0,
  //     120.0,
  //     120.0,
  //     120.0,
  //   ],
  // };
  //
  // Widget trophyWidget(double perc, String title, double reward) {
  //
  //   final Color primaryColor = Theme.of(context).colorScheme.primary;
  //   final Color lightContainerColor = Theme.of(context).colorScheme.primaryContainer;
  //
  //   return SizedBox(
  //     height: 150,
  //     width: 150,
  //     child: CircularPercentIndicator(
  //       radius: 90,
  //       lineWidth: 20,
  //       percent: perc,
  //       circularStrokeCap: CircularStrokeCap.round,
  //       backgroundColor: Colors.black.withOpacity(0.1),
  //       progressColor: primaryColor.withOpacity(0.8),
  //       animation: true,
  //       animateFromLastPercent: true,
  //       center: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           const FaIcon(FontAwesomeIcons.trophy),
  //           const SizedBox(height: 5),
  //           Text(title, style: Theme.of(context).textTheme.displaySmall, textAlign: TextAlign.center),
  //           const SizedBox(height: 5),
  //           Text("${(perc * 100).toStringAsFixed(0)}%", style: Theme.of(context).textTheme.displayMedium),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // @override
  // Widget build(BuildContext context) {
  //
  //   final Color backgroundColor = Theme.of(context).colorScheme.background;
  //
  //   return Scaffold(
  //     backgroundColor: backgroundColor,
  //     appBar: AppBar(
  //       leading: IconButton(
  //         onPressed: () => Scaffold.of(context).openDrawer(),
  //         splashRadius: 25,
  //         icon: Icon(
  //             Icons.menu_rounded,
  //             color: Theme.of(context).colorScheme.primary
  //         ),
  //       ),
  //       title: Text("Erfolge", style: Theme.of(context).textTheme.titleMedium),
  //       backgroundColor: Theme.of(context).colorScheme.background,
  //       elevation: 0,
  //     ),
  //     body: ListView(
  //       physics: const NeverScrollableScrollPhysics(),
  //       padding: const EdgeInsets.symmetric(horizontal: 20),
  //       children: [
  //         Text("Erreiche Erfolge, um dir jeweil 120 Tracktaler zu sichern!", style: Theme.of(context).textTheme.displayMedium, textAlign: TextAlign.center,),
  //         const SizedBox(height: 15),
  //         GridView.builder(
  //           shrinkWrap: true,
  //           physics: const NeverScrollableScrollPhysics(),
  //           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //             crossAxisCount: 2,
  //             crossAxisSpacing: 0,
  //             mainAxisSpacing: 0,
  //           ),
  //           itemCount: trophies["percentages"].length,
  //           itemBuilder: (context, index) {
  //             return trophyWidget(trophies["percentages"][index], trophies["headlines"][index], trophies["reward"][index]);
  //           },
  //         ),
  //       ],
  //     )
  //   );
  // }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.background;

    return Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            splashRadius: 25,
            icon: Icon(
                Icons.menu_rounded,
                color: Theme.of(context).colorScheme.primary
            ),
          ),
          title: Text("TEST", style: Theme.of(context).textTheme.titleMedium),
          backgroundColor: Theme.of(context).colorScheme.background,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            children: [
              FluttermojiCircleAvatar(
                // backgroundColor: Colors.grey[200],
                // radius: 100,
              ),
              FluttermojiCustomizer(),
              // FluttermojiSaveWidget()
            ],
          ),
        ),
    );
  }
}
