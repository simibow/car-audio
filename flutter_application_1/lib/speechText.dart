import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class MyWidget extends StatefulWidget {
  @override
  _MyWidgetState createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  late SpeechToText _speech;
  bool _isListening = false; // Listening only when necessary
  String _text = "Press the button to start speaking"; // It isn't hardcoded because the text changes as we speak

  @override
  void initState() {
    super.initState();
    _speech = SpeechToText(); // Speech will be initialized here
    _requestPermission();
  }

  Future<void> _requestPermission() async {
    final status = await Permission.microphone.request(); // Get microphone permission
    if (status.isGranted) {
      print('Permission granted'); // Permission granted
    } else {
      print('Permission denied'); // permission denied
    }
  }

  void _listen() async {
    if (!_isListening) { // checks if it's not currently listening
      bool available = await _speech.initialize();

      if (available) {
        setState(() => _isListening = true); // If speech recognition available then start listening
        _speech.listen(
          onResult: (result) {
            setState(() {
              _text = result.recognizedWords; // The speech is then printed in the same text field
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false); // Stop listening
      _text = "Press the button to start speaking"; // Revert it back to the hint text
      _speech.stop(); 
    }
  }

// Build the UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('THE APP'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: TextEditingController(text: _text), // Display what is being said, being updated all the time
              maxLines: null,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                // hintText: 'Speech-to-text output will appear here',
              ),
            ),
            SizedBox(height: 20),

            ElevatedButton(
              onPressed: _listen,
              child: Text(_isListening ? 'Stop Listening' : 'Start Listening'), // Depending on whether the microphone is working or not, different text is displayed in the button
            ),
          ],
        ),
      ),
    );
  }
}
