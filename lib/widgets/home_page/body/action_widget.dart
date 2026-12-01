import 'package:flutter/material.dart';
import 'package:petrack/utils/algorithms.dart';
import 'package:sidebarx/sidebarx.dart';
import 'package:zoom_tap_animation/zoom_tap_animation.dart';

class ActionWidget extends StatelessWidget {

  final SidebarXController controller;

  ActionWidget({Key? key, required this.controller}) : super(key: key);

  // final Color _containerColor = Styles.darkContainer;

  @override
  Widget build(BuildContext context) {

    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return ZoomTapAnimation(
      onTap: () => Algorithms().waterAlgorithm(),
      // onTap: () => controller.selectIndex(1),
      child: Container(
        height: 200,
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: containerColor,
          boxShadow: [BoxShadow(
            offset: const Offset(0, 2),
            blurRadius: 3,
            color: Colors.black.withOpacity(0.1)
          )]
        ),
      ),
    );
  }
}
