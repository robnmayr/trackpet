import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/services.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'package:petrack/main.dart';
import 'package:petrack/widgets/statistic_page/line_chart.dart';
import 'package:petrack/widgets/statistic_page/step_graph.dart';
import 'package:petrack/widgets/statistic_page/water_graph.dart';

import '../../widgets/drawer.dart';

class StatisticPage extends StatefulWidget {
  StatisticPage({Key? key}) : super(key: key);

  @override
  State<StatisticPage> createState() => _StatisticPageState();
}

class _StatisticPageState extends State<StatisticPage> {
  // === Water-Variables ===
  final CarouselController _waterCarouselController = CarouselController();
  
  bool pressAttentionWater1 = true;

  bool pressAttentionWater2 = false;

  bool pressAttentionWater3 = false;

  int _currentWater = 0;

  String waterHeadline = "Wasser - letzte Woche";

  final List<Widget> _waterGraphs = [
    Builder(
      builder: (context) {
        return Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(
                    offset: const Offset(0, 2),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.1)
                )]
            ),
            child: const WaterGraph(spanIndex: 1)
        );
      }
    ),
    Builder(
      builder: (context) {
        return Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(
                    offset: const Offset(0, 2),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.1)
                )]
            ),
            child: const WaterGraph(spanIndex: 2)
        );
      }
    ),
    Builder(
      builder: (context) {
        return Container(
            margin: const EdgeInsets.symmetric(vertical: 5),
            decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(
                    offset: const Offset(0, 2),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.1)
                )]
            ),
            child: const WaterGraph(spanIndex: 3)
        );
      }
    ),
  ];

  // === Step-Widgets ===
  final CarouselController _stepCarouselController = CarouselController();

  bool pressAttentionStep1 = true;

  bool pressAttentionStep2 = false;

  bool pressAttentionStep3 = false;

  int _currentStep = 0;

  String stepHeadline = "Schritte - letzte Woche";

  final List<Widget> _stepGraphs = [
    Builder(
        builder: (context) {
          return Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(
                      offset: const Offset(0, 2),
                      blurRadius: 3,
                      color: Colors.black.withOpacity(0.1)
                  )]
              ),
              child: const StepGraph(spanIndex: 1)
          );
        }
    ),
    Builder(
        builder: (context) {
          return Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(
                      offset: const Offset(0, 2),
                      blurRadius: 3,
                      color: Colors.black.withOpacity(0.1)
                  )]
              ),
              child: const StepGraph(spanIndex: 2)
          );
        }
    ),
    Builder(
        builder: (context) {
          return Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(
                      offset: const Offset(0, 2),
                      blurRadius: 3,
                      color: Colors.black.withOpacity(0.1)
                  )]
              ),
              child: const StepGraph(spanIndex: 3)
          );
        }
    ),
  ];

  void _onSlide(int index, String type) {

    HapticFeedback.lightImpact();

    setState(() {
      if(type == "Water") {
        _currentWater = index;
        if(index == 0) {
          waterHeadline = "Wasser - letzte Woche";
        } else if(index == 1) {
          waterHeadline = "Wasser - letzter Monat";
        } else {
          waterHeadline = "Wasser - letztes Jahr";
        }
      } else {
        _currentStep = index;
        if(index == 0) {
          stepHeadline = "Schritte - letzte Woche";
        } else if(index == 1) {
          stepHeadline = "Schritte - letzter Monat";
        } else {
          stepHeadline = "Schritte - letztes Jahr";
        }
      }
    });
  }

  // void getHeadline(String type) {
  //   setState(() {
  //     if(type == "Water") {
  //       if(_waterIndex == 1) {
  //         waterHeadline = "Schritte - letzte Woche";
  //       } else if(_waterIndex == 2) {
  //         waterHeadline = "Schritte - letzter Monat";
  //       } else {
  //         waterHeadline = "Schritte - letztes Jahr";
  //       }
  //     } else {
  //       if(_stepIndex == 1) {
  //         stepHeadline = "letzte Woche";
  //       } else if(_stepIndex == 2) {
  //         stepHeadline = "letzter Monat";
  //       } else {
  //         stepHeadline = "letztes Jahr";
  //       }
  //     }
  //   });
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
        title: Text("Statistik", style: Theme.of(context).textTheme.titleMedium),
        backgroundColor: Theme.of(context).colorScheme.background,
        elevation: 0,
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return Column(
      children: [
        const SizedBox(height: 50),
        headline(waterHeadline),
        // _buttonRow(context, () => _onPress(1, "Water"), () => _onPress(2, "Water"), () => _onPress(3, "Water"), pressAttentionWater1, pressAttentionWater2, pressAttentionWater3),
        _carousel(context, "Water", _waterCarouselController, _waterGraphs, _currentWater),

        const SizedBox(height: 20),

        headline(stepHeadline),
        // _buttonRow(context, () => _onPress(1, "Step"), () => _onPress(2, "Step"), () => _onPress(3, "Step"), pressAttentionStep1, pressAttentionStep2, pressAttentionStep3),
        _carousel(context, "Step", _stepCarouselController, _stepGraphs, _currentStep),

        // const Spacer(),
        // ElevatedButton(onPressed: () => setState(() {
        //   lade = !lade;
        // }), child: const Text("Test"))
      ],
    );
  }

  Widget headline(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Spacer()
        ],
      ),
    );
  }

  Widget _buttonRow(BuildContext context, Function() function1, Function() function2, Function() function3, bool attention1, bool attention2, bool attention3) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
              onPressed: () => function1,
              style: TextButton.styleFrom(
                  foregroundColor: primaryColor,
                  backgroundColor: attention1 ? containerColor : null,
                  shape: const StadiumBorder()
              ),
              child: Text("letzte Woche", style: Theme.of(context).textTheme.displaySmall)
          ),
          TextButton(
              onPressed: () => function2,
              style: TextButton.styleFrom(
                  foregroundColor: primaryColor,
                  backgroundColor: attention2 ? containerColor : null,
                  shape: const StadiumBorder()
              ),
              child: Text("letzter Monat", style: Theme.of(context).textTheme.displaySmall)
          ),
          TextButton(
              onPressed: () => function3,
              style: TextButton.styleFrom(
                  foregroundColor: primaryColor,
                  backgroundColor: attention3 ? containerColor : null,
                  shape: const StadiumBorder()
              ),
              child: Text("letztes Jahr", style: Theme.of(context).textTheme.displaySmall)
          ),
        ],
      ),
    );
  }

  Widget _carousel(BuildContext context, String type, CarouselController controller, List<Widget> graphs, int current) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CarouselSlider(
          carouselController: controller,
          options: CarouselOptions(
              autoPlay: false,
              aspectRatio: 1.9,
              enlargeCenterPage: true,
              onPageChanged: (index, reason) => _onSlide(index, type)
          ),
          // items: lade ? _loadingScreens : _graphs,
          items: graphs,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: graphs.asMap().entries.map((entry) {
            return GestureDetector(
              onTap: () => controller.animateToPage(entry.key),
              child: Container(
                width: 10,
                height: 10,
                margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primaryColor.withOpacity(current == entry.key ? 1.0 : 0.4)
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// const ModelViewer(
// src: 'assets/pets/3Dmodels/penguin.gltf',
// ar: true,
// autoPlay: true,
// autoRotate: true,
// disableZoom: true,
// disableTap: false,
// disablePan: true,
// ),
