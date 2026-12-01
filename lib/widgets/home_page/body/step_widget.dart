import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:petrack/utils/algorithms.dart';
import 'package:petrack/utils/images.dart';
import 'package:petrack/widgets/home_page/header/hunger_widget.dart';

class StepWidget extends StatefulWidget {
  const StepWidget({Key? key}) : super(key: key);

  @override
  State<StepWidget> createState() => _StepWidgetState();
}

class _StepWidgetState extends State<StepWidget> {

  late double _percentage;

  @override
  void initState() {
    super.initState();
    _percentage = _getPercentage();
  }

  double _getPercentage() {
    return 1.0;
  }

  @override
  Widget build(BuildContext context) {

    final Color backgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color textColor = Theme.of(context).colorScheme.tertiary;
    final Color lightContainerColor = Theme.of(context).colorScheme.secondaryContainer;

    return Container(
      height: 215,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Stack(
        children: [
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: Container(
              height: 200,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: backgroundColor,
                  boxShadow: [BoxShadow(
                      offset: const Offset(0, 2),
                      blurRadius: 3,
                      color: Colors.black.withOpacity(0.1)
                  )]
              ),
              child: Row(
                children: [
                  SizedBox(
                    height: 160,
                    width: 160,
                    child: CircularPercentIndicator(
                      radius: 80,
                      lineWidth: 20,
                      percent: _percentage,
                      circularStrokeCap: CircularStrokeCap.round,
                      backgroundColor: Colors.black.withOpacity(0.1),
                      progressColor: primaryColor.withOpacity(0.8),
                      animation: true,
                      animateFromLastPercent: true,
                      center: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text("8267", style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis,),
                          Text("Schritte", style: Theme.of(context).textTheme.displayMedium,),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Symbols.steps, size: 30, color: textColor),
                          const SizedBox(width: 5),
                          Text("Schritte", style: Theme.of(context).textTheme.titleLarge)
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 100,
                        width: 180,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        decoration: BoxDecoration(
                          color: lightContainerColor,
                          borderRadius: BorderRadius.circular(20)
                        ),
                        child: Column(
                          children: [
                            Text("verbrannte Kalorien", style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 15)),
                            Text("(geschätzt)", style: Theme.of(context).textTheme.labelMedium?.copyWith(fontSize: 15)),
                            const SizedBox(height: 5),
                            Text("${Algorithms().stepToCaloriesAlgorithm(8267).toStringAsFixed(2)} cal", style: Theme.of(context).textTheme.titleMedium)
                          ],
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              height: 30,
              width: 85,
              padding: const EdgeInsets.only(left: 10, right: 5),
              decoration: BoxDecoration(
                  color: lightContainerColor,
                  borderRadius: BorderRadius.circular(15)
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text("+${120.toString()}", style: Theme.of(context).textTheme.displayMedium),
                  const SizedBox(width: 5),
                  talerAsset
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
