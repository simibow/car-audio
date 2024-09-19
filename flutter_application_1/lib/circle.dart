import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class BeatingCircle extends StatefulWidget {
  const BeatingCircle({super.key});

  @override
  State<BeatingCircle> createState() => _BeatingCircleState();
}

class _BeatingCircleState extends State<BeatingCircle>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  late final AnimationController _controllerSecond;
  late final Animation<double> _animationSecond;

   @override
  void initState() {
    super.initState();
    // First AnimationController and Animation
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.fastOutSlowIn,
      ),
    );

    // Second AnimationController and Animation for extra design
    _controllerSecond = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _animationSecond = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _controllerSecond,
        curve: Curves.fastOutSlowIn,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _controllerSecond.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Circle Test', style: TextStyle(fontSize: 20)),
        backgroundColor: Colors.purple,
      ),
      body: Center(
        child:
        Stack (
          alignment: Alignment.center,
        children: [
          ScaleTransition(
            scale: _animation,
            child: Container( // First container is at the bottom of the screen
              width: 370,
              height: 370,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.shade900,
              ),
            ),
          ),
          ScaleTransition(
            scale: _animationSecond,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.shade600.withOpacity(0.7),
              ),
            ),
          ),
          ScaleTransition(
            scale: _animation,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.shade100.withOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
