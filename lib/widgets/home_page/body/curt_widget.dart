import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:petrack/utils/images.dart';
import 'package:petrack/utils/texts.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class CURTWidget extends StatelessWidget {

  final SidebarXController controller;

  const CURTWidget({Key? key, required this.controller}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;
    final Color textColor = Theme.of(context).colorScheme.tertiary;

    return Stack(
      children: [
        _headline("AI-Fitnesstrainer", context),
        ZoomTapAnimation(
          onTap: () {
            HapticFeedback.mediumImpact();
            controller.selectIndex(2);
          },
          child: SizedBox(
            height: 250,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    height: 200,
                    margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: containerColor,
                        boxShadow: [BoxShadow(
                            offset: const Offset(0, 2),
                            blurRadius: 3,
                            color: Colors.black.withOpacity(0.1)
                        )]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Icon(
                            //   Icons.smart_toy_outlined,
                            //   color: textColor,
                            //   size: 35,
                            // ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                FaIcon(
                                  FontAwesomeIcons.robot,
                                  color: textColor,
                                  size: 30,
                                ),
                                const SizedBox(height: 6)
                              ],
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "C.U.R.T",
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                        Container(
                          width: 160,
                          height: 100,
                          child: Text(
                            textMap["curt_widget"]!,
                            style: Theme.of(context).textTheme.displayMedium,
                            softWrap: true,
                            // textAlign: TextAlign.justify,
                          ),
                        ),
                        Text(
                          "Jetzt zum Coach!",
                          style: Theme.of(context).textTheme.displaySmall,
                          softWrap: true,
                          // textAlign: TextAlign.justify,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                    right: 25,
                    bottom: 10,
                    child: curtSideAsset
                )
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _headline(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

}
