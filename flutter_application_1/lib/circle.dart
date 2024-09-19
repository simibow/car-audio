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

  @override
  void initState() {
    super.initState();
    _controller = AnimationController( // Controls the behavior of the animaion
      duration: const Duration(seconds: 1), // Duration faster/slower
      vsync: this, // Synchronize with the screen refreshing
    )..repeat(reverse: true);
   _animation = Tween<double>(begin: 1.0, end: 0.8).animate( // Shrink it only until like half , tween names the start and end values
      CurvedAnimation(
        parent: _controller,
        curve: Curves.fastOutSlowIn, //
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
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
            child: Container( // First container is at the bottom
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.shade900,
              ),
            ),
          ),
          ScaleTransition(
            scale: _animation,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.shade600,
              ),
            ),
          ),
          ScaleTransition(
            scale: _animation,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.shade100,
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}
