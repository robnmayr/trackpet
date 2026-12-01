import 'dart:async';
import 'dart:math';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:hive/hive.dart';
import 'package:petrack/utils/images.dart';
import 'package:petrack/utils/texts.dart';


class AIPage extends StatefulWidget {
  const AIPage({Key? key}) : super(key: key);

  @override
  State<AIPage> createState() => _AIPageState();
}

class _AIPageState extends State<AIPage> {

  Box userBox = Hive.box("userBox");

  final TextEditingController _controller = TextEditingController();
  String responseText= "";

  String _response = "dawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuhdawjdiawdouahwudhaiuhwiudhaiuwhduhawiudhaiuwhdiuh";
  late String _initialMessage;

  double _containerHeight = 200;
  bool _containerExpanded = false;
  bool _isExpanding = false;

  @override
  void initState() {
    super.initState();

    Map<String, dynamic> test = userBox.get("petHat");

    // Choose random initial Message of C.U.R.T.
    Random random = Random();
    int randomNr = random.nextInt(textMap["initial_messages"].length);
    _initialMessage = textMap["initial_messages"][randomNr];

    // _trainAI();

    _response = _initialMessage;
  }

  @override
  void dispose() {
    super.dispose();
  }

  void animateContainer() async {
    setState(() {
      if(!_containerExpanded) {
        _isExpanding = true;
        _containerExpanded = true;

        Future.delayed(const Duration(milliseconds: 100), () {
          setState(() {
            _containerHeight = 500;
          });
        });
      } else {
        _containerHeight = 200;
        _containerExpanded = false;
      }

    });
  }

  void _trainAI() {
    debugPrint("AI trained!");
  }

  void _getResponse() {}

  @override
  Widget build(BuildContext context) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color backgroundColor = Theme.of(context).colorScheme.background;
    final Color containerColor = Theme.of(context).colorScheme.primaryContainer;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          splashRadius: 25,
          icon: Icon(
              Icons.menu_rounded,
              color: primaryColor
          ),
        ),
        title: Text("C.U.R.T.", style: Theme.of(context).textTheme.titleMedium),
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 10),
        //     child: IconButton(
        //       onPressed: () {},
        //       splashRadius: 25,
        //       icon: Icon(
        //           Icons.info_outline_rounded,
        //           color: primaryColor
        //       ),
        //     ),
        //   ),
        // ],
        backgroundColor: backgroundColor,
        elevation: 0,
      ),
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimationLimiter(
              child: AnimationConfiguration.staggeredList(
                position: 1,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50,
                  child: FadeInAnimation(
                    child: curtFrontAsset,
                  ),
                ),
              ),
            )
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Container(
              height: 65,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: BorderRadius.circular(33),
                boxShadow: [BoxShadow(
                    offset: const Offset(0, 2),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.1)
                )]
              ),
              child: TextField(
                keyboardType: TextInputType.multiline,
                maxLines: 2,
                minLines: 1,
                style: Theme.of(context).textTheme.labelSmall!,
                decoration: InputDecoration(
                  hintText: "Frage etwas...",
                  suffix: IconButton(
                    onPressed: () => null,
                    splashRadius: 25,
                    icon: const Icon(Icons.send_rounded),
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  border: InputBorder.none
                ),
              ),
            ),
          ),

          Positioned(
            left: 0,
            right: 0,
            top: 20,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              onEnd: () => setState(() => _isExpanding = false),
              height: _containerHeight,
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.only(left: 10, right: 10, top: 10),
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(
                    offset: const Offset(0, 2),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.1)
                )]
              ),
              child: !_isExpanding ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: _containerHeight - 60,
                    child: Scrollbar(
                      child: SingleChildScrollView(
                        // child: _showText ? Text(
                        //   initial_message,
                        //   softWrap: true,
                        // ) : Text(""),
                        child: DefaultTextStyle(
                          style: Theme.of(context).textTheme.labelSmall!,
                          child: AnimatedTextKit(
                            isRepeatingAnimation: false,
                            animatedTexts: [
                              TyperAnimatedText(
                                _response,
                                speed: _containerExpanded
                                  ? const Duration(milliseconds: 10)
                                  : const Duration(milliseconds: 20)
                              )
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      const Spacer(),
                      IconButton(
                        onPressed: animateContainer,
                        splashRadius: 20,
                        icon: _containerExpanded
                          ? const Icon(Icons.expand_less)
                          : const Icon(Icons.expand_more)
                      )
                    ],
                  )
                ],
              ) : const SizedBox(),
            ),
          ),
        ],
      )
    );
  }
}
