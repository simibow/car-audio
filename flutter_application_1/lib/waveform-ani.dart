import 'package:flutter/material.dart';

class WaveformAni extends StatefulWidget {
  const WaveformAni({
    Key? key,
    required this.duration,
    // required this.heightFactor
    
  }) : super(key: key);

  final int duration;
  //final double heightFactor;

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
      setState(() {
        
      });
    });
    animationController.repeat(reverse:true);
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

  //List<Color> colors = [Colors.blueAccent, Colors.greenAccent, Colors.redAccent, Colors.yellowAccent];
  List<int> duration = [900, 700, 600, 800, 500];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 50.0, right: 50.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: new List<Widget>.generate(8, (index) => WaveformAni(duration: duration[index % 5])), //, color: colors[index%4]
      ),
    );
  }
}