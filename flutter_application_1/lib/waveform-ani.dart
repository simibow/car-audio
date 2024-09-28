import 'package:flutter/material.dart';

class WaveformAni extends StatefulWidget {
  const WaveformAni({
    Key? key,
    required this.duration,
    required this.isPlaying
    
  }) : super(key: key);

  final int duration; // used to calculate the duration of the animation of each waveform bar
  final bool isPlaying; // tracks if the audio player is currently playing a song; used to pause/play the animation

  @override
  _WaveformAniState createState() => _WaveformAniState();
}

class _WaveformAniState extends State<WaveformAni> with SingleTickerProviderStateMixin{

  late Animation<double> animation;
  late AnimationController animationController;

  @override
  void initState() {
    super.initState();
    animationController = AnimationController(duration: Duration(milliseconds: widget.duration), vsync: this);
    final curvedAnimation = CurvedAnimation(parent: animationController, curve:Curves.decelerate);

    animation = Tween<double>(begin:0, end:100).animate(curvedAnimation)..addListener(() {
      setState(() {});
    });

    // Start the animation if `isPlaying` is true at the start
    if (widget.isPlaying) {
      animationController.repeat(reverse: true);
    }
  }
 
  @override
  void didUpdateWidget(WaveformAni oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPlaying != widget.isPlaying) {
      if (widget.isPlaying) {
        animationController.repeat(reverse: true); // Resume animation
      } else {
        animationController.stop(); // Pause the animation
      }
    }
  }

  @override
  void dispose() {
    animationController.dispose();  // Clean up the animation controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      decoration: BoxDecoration(
        //color: widget.color,
        borderRadius: BorderRadius.circular(5),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent, // Transparent at the edges
            Colors.white.withOpacity(0.4), // White at the center
            Colors.white.withOpacity(0.5),
            Colors.white.withOpacity(0.4),
            Colors.transparent, // Transparent at the edges
          ],
          stops: [0, 0.2, 0.5, 0.8, 1.0], // Control how far the white spreads
        ),
      ),
      height: animation.value,
    );
    
  }
}

// to be displayed in the listening page
class MusicVisualizer extends StatelessWidget {

  List<int> duration = [900, 700, 600, 800, 500];

  final bool isPlaying; // determines if a song is playing at the moment
  MusicVisualizer({required this.isPlaying});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 50.0, right: 50.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: new List<Widget>.generate(8, (index) => 
        WaveformAni(duration: duration[index % 5], isPlaying: isPlaying,))
      ),
    );
  }
}