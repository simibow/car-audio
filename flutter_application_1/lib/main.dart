import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:audioplayers/audioplayers.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';
void main() {
  runApp(MyApp());
}
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notification Warning',
      theme: ThemeData(
        primarySwatch: Colors.purple,
      ),
      home: WarningScreen(),
    );
  }
}

class WarningScreen extends StatefulWidget {
  @override
  _WarningScreenState createState() => _WarningScreenState();
}

class _WarningScreenState extends State<WarningScreen> {
  bool _showWarning = false; // At first don't display the warning container
  Timer? _timer;
  AudioPlayer _audioPlayer = AudioPlayer(); // Initialize the AudioPlayer for the alert

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

// Display warning every 4 seconds for testing purposes
  void _startTimer() {
    _timer?.cancel(); // Cancel any existing timers
    _timer = Timer.periodic(Duration(seconds: 4), (timer) {
      if (!_showWarning) { // If the warning is showing, don't keep printing new warning in the console (pause timer)
        setState(() {
        _showWarning = true;
        _playAlertSound(); // Play the alert sound
        print('Warning printed');
      });
      };
    });
  }

    // Play the alert sound
  Future<void> _playAlertSound() async {
    await _audioPlayer.play(AssetSource('assets/alert.mp3')); 
  }

// Function to turn off the warning when the "OK" button is pressed
  void _dismissWarning() {
    setState(() {
      _showWarning = false;
      print('Warning dismissed');
    });
    _startTimer(); // After closing the button, start timer again
  }

// After displaying the warning close it
  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose(); // Dispose the audio player to free resources
    super.dispose();
  }

// The UI of the app

  @override
  Widget build(BuildContext context) {
    return SafeArea(
    child: MaterialApp(
      debugShowCheckedModeBanner: false, // Hide the debug tag
      theme: ThemeData(
        fontFamily: 'Inter',
      ),
      home: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          centerTitle: true, // Center the title
          title: const Text(
            'THE APP',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () {
                // Navigation logic goes here
                // Example:
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (context) => SettingsPage()),
                // );
              },
            ),
          ],
        ),
      body: Stack(
          children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Streamer',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Blablabla',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            
            if (_showWarning) ...[ // If the warning is displayed we want to darken the background
              // Dark transparent overlay
              Positioned.fill(
                child: Container(
                  color: Colors.black.withOpacity(0.5), // Dark overlay with opacity
                ),
              ),
              // Warning box
              Center(
                child: Container(
                  margin: EdgeInsets.all(24),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade800, // Warning background color
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Warning: TAKE A BREAK. You have been driving for more than 6 hours.',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),

                      SizedBox(height: 10),

                      ElevatedButton(
                        onPressed: _dismissWarning, // Button to close the warning
                        child: Text('OK'),
                      ),
                    ],
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    ),
  );
}}