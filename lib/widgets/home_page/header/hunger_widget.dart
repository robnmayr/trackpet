import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class HungerWidget extends StatefulWidget {

  final double? width;
  final double? height;
  final double? health;

  const HungerWidget({Key? key, this.width, this.height, this.health}) : super(key: key);

  @override
  State<HungerWidget> createState() => _HungerWidgetState();
}

class _HungerWidgetState extends State<HungerWidget> {

  late final double _barWidth;
  late final double _barHeight;

  @override
  void initState() {
    super.initState();
    _barWidth = widget.width ?? 225;
    _barHeight = widget.height ?? 20;
  }

  @override
  Widget build(BuildContext context) {

    final Color barProgressColor = Theme.of(context).colorScheme.primary;
    final Color barBackgroundColor = Theme.of(context).colorScheme.primaryContainer;
    final Color foregroundColor = Theme.of(context).colorScheme.onSurface;
    final Color iconBackgroundColor = Theme.of(context).colorScheme.background;
    final Color iconColor = barBackgroundColor;

    var brightness = MediaQuery.of(context).platformBrightness;
    bool isDarkMode = brightness == Brightness.dark;

    return SizedBox(
      height: 60,
      width: _barWidth + 60,
      child: Stack(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: isDarkMode ? iconBackgroundColor : foregroundColor,
              border: Border.all(
                color: barBackgroundColor,
                width: 6
              ),
              shape: BoxShape.circle
            ),
            child: ClipOval(
                // child: Icon(Symbols.gastroenterology, size: AppLayout.getHeight(50), color: iconColor)),
                child: Column(
                  children: [

                    // const SizedBox(height: 5),
                    // SvgPicture.asset(
                    //   'assets/icons/heart.svg',
                    //   height: 40,
                    //   width: 40,
                    //   color: Theme.of(context).colorScheme.primaryContainer)
                    const SizedBox(height: 8),
                    FaIcon(FontAwesomeIcons.heartPulse, size: 35, color: barBackgroundColor,)
                  ],
                )
            )
          ),
          Positioned(
            bottom: (60 - _barHeight) / 2,
            right: 5,
            child: Container(
              height: _barHeight,
              width: _barWidth,
              decoration: BoxDecoration(
                color: barBackgroundColor,
                borderRadius: const BorderRadius.only(topRight: Radius.circular(12), bottomRight: Radius.circular(12))
              ),
              child: LinearPercentIndicator(
                percent: widget.health ?? 1.0,
                width: _barWidth,
                lineHeight: _barHeight - 10,
                barRadius: const Radius.circular(12),
                backgroundColor: barBackgroundColor,
                progressColor: barProgressColor.withOpacity(0.8),
                animation: true,
                animateFromLastPercent: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}