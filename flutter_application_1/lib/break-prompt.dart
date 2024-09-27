import 'package:flutter/material.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

// Creating the warning screen that pops up (function)
class BreakPrompt extends StatefulWidget {

  final bool isDeviceStatic; // track whether you are in drive or static mode; init as static mode
  // Modify the constructor to accept isDeviceStatic
  const BreakPrompt({Key? key, required this.isDeviceStatic}) : super(key: key);

  @override
  BreakPromptState createState() => BreakPromptState();
}

class BreakPromptState extends State<BreakPrompt> {

  bool _showWarning = false; // At first don't display the warning container
  Timer? _timer;
  late AudioPlayer _audioPlayer; // Initialize the sound
  OverlayEntry? _overlayEntry; // Overlay entry for displaying the warning
  


  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _startTimer();
  }

  // Start a timer of 1 minute if the device is moving

  void _startTimer() {
    // start the timer when drive mode is enabled
    if (!widget.isDeviceStatic) {
      _timer?.cancel(); // Cancel any existing timer
      _timer = Timer.periodic(Duration(seconds: 30), (timer) {
        if (_overlayEntry == null) {
          // Show the warning overlay only if it is not already visible
          showWarningOverlay();
          _playAlertSound();
        }
      });
    }
    else {
    _timer?.cancel(); // Stop the timer if the device is static
    print('Device is static, stopping the popup timer.');
    }
  }

  // Play the alert sound
  Future<void> _playAlertSound() async {
    await _audioPlayer.play(AssetSource('alert.mp3'));
    print('Alert queued to play');
  }

  // Function to show the warning as an overlay
  void showWarningOverlay() {
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          // Black overlay
          Container(
            color: Colors.black.withOpacity(0.6),
          ),
          // Warning content
          Center(
            child: Container(
              margin: EdgeInsets.all(24),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.purple.shade800,
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Warning: TAKE A BREAK. You have been driving for more than 6 hours.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _dismissWarning,
                    child: const Text('OK'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    // Insert the overlay into the screen
    Overlay.of(context)?.insert(_overlayEntry!);
  }

  // Function to turn off the warning when the "OK" button is pressed
  void _dismissWarning() {
    setState(() {
      _overlayEntry?.remove();
      _overlayEntry = null;
    });

    _startTimer();
  }

  // After displaying the warning close it
  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    _overlayEntry?.remove(); // Remove overlay if still displayed
    super.dispose();
  }

    // Main widget's build method, which doesn't display anything directly
  @override
  Widget build(BuildContext context) {
    return SizedBox.shrink(); // The actual UI is handled by the overlay
  }

  // // UI of the warning
  // @override
  // Widget build(BuildContext context) {
  //   return _showWarning
  //       ? Stack(
  //           children: [
  //             // Black overlay
  //             Container( // Doesnt work
  //               color: Colors.black.withOpacity(0.6),
  //             ),
  //             // Warning content
  //             Center(
  //               child: Container(
  //                 margin: EdgeInsets.all(24),
  //                 padding: EdgeInsets.all(16),
  //                 decoration: BoxDecoration(
  //                   color: Colors.purple.shade800,
  //                   borderRadius: BorderRadius.circular(12.0),
  //                 ),
  //                 child: Column(
  //                   children: [
  //                     Text(
  //                       'Warning: TAKE A BREAK. You have been driving for more than 6 hours.',
  //                       style: TextStyle(color: Colors.white, fontSize: 16),
  //                       textAlign: TextAlign.center,
  //                     ),
  //                     SizedBox(height: 10),
  //                     ElevatedButton(
  //                       onPressed: _dismissWarning,
  //                       child: Text('OK'),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             ),
  //           ],
  //         )
  //       : SizedBox.shrink(); // Display nothing if no warning
  // }
}