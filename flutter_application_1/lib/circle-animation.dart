import 'package:flutter/material.dart';

class PulsatingCircles extends StatefulWidget {
  final double? elevation; // Accept elevation as a parameter
  const PulsatingCircles({Key? key, this.elevation}) : super(key: key);

  @override
  _PulsatingCirclesState createState() => _PulsatingCirclesState();
}

class _PulsatingCirclesState extends State<PulsatingCircles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  // Separate animations for inner and outer circles
  late Animation<double> _innerScaleAnimation;
  late Animation<double> _innerOpacityAnimation;
  late Animation<double> _outerScaleAnimation;
  late Animation<double> _outerOpacityAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize the AnimationController
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true); // Repeats the animation in a reverse loop

    // Inner circles: Subtle scaling and opacity changes
    _innerScaleAnimation = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _innerOpacityAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Outer circles: More noticeable scaling and opacity changes
    _outerScaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _outerOpacityAnimation = Tween<double>(begin: 0.3, end: 0.6).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose(); // Dispose the controller when done
    super.dispose();
  }

  // Function to determine the color based on elevation
  // IMPORTANT: if you adjust the elevation cap value, you should also adjust the ones at:
  // - List<MeshGradientPoint> at listening-page.dart
  // - _positionStreamSubscription = Geolocator.getPositionStream at listening-page.dart
  Color _getColorBasedOnElevation() {
    if (widget.elevation != null && widget.elevation! > 20) {
      return const Color(0xFF800E13); // red color for elevation > 20 meters
    } else {
      return const Color.fromARGB(255, 99, 3, 154); // purple color for elevation =< 20 meters; 0xFF190028, 0xFF220135
    }
  }

  // Widget to build each circle with the specified radius and opacity
  Widget _buildCircle(
    double radius, double opacity, Animation<double> scaleAnimation) {
    return ScaleTransition(
      scale: scaleAnimation,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _getColorBasedOnElevation().withOpacity(opacity),
        ),
        ),
      );
  }

  // widget to build a circle with radial gradient
  Widget _buildRadialGradientCircle(
      double radius, Animation<double> scaleAnimation) {
    return ScaleTransition(
      scale: scaleAnimation,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              Colors.transparent,
              _getColorBasedOnElevation().withOpacity(0.4),
            ],
            stops: [0.5, 1.0],
          ),
        ),
      ),
    );
  }

  // widget to build a circle with radial gradient
  Widget _buildReverseRadialGradientCircle(
      double radius, Animation<double> scaleAnimation) {
    return ScaleTransition(
      scale: scaleAnimation,
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              _getColorBasedOnElevation().withOpacity(0.4),
              Colors.transparent,
            ],
            stops: [0.3, 1.0],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Stack to overlay circles of increasing radius and decreasing opacity
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer Circles with more noticeable scaling and opacity changes
            FadeTransition(
              opacity: _outerOpacityAnimation,
              child: _buildCircle(160, 0.3, _outerScaleAnimation),
            ),
            FadeTransition(
              opacity: _outerOpacityAnimation,
              child: _buildCircle(140, 0.4, _outerScaleAnimation),
            ),
            // Inner Circles with more subtle changes
            FadeTransition(
              opacity: _innerOpacityAnimation,
              child: _buildRadialGradientCircle(100, _innerScaleAnimation),
            ),
            FadeTransition(
              opacity: _innerOpacityAnimation,
              child: _buildReverseRadialGradientCircle(60, _innerScaleAnimation),
            ),
          ],
        );
      },
    );
  }
}