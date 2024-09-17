import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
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
        print('Warning printed');
      });
      };
    });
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
    super.dispose();
  }

// The UI of the app

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('THE APP'), // Design to be adjusted
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Streamer',
              style: TextStyle(fontSize: 18),
            ),
            SizedBox(height: 20),
            _showWarning // When the function is triggered display this 
                ? Container(
                    padding: EdgeInsets.all(16),
                    color: Colors.purple.shade800,
                    child: Column(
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
                  )
                : Container(), // Empty container when no warning is shown
          ],
        ),
      ),
    );
  }
}