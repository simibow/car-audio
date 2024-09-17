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
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            setState(() {
              _text = result.recognizedWords;
            });
          },
        );
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

// Build the UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Speech to Text Example'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: TextEditingController(text: _text),
              maxLines: null,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'Speech-to-text output will appear here', // Display what is being said
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _listen,
              child: Text(_isListening ? 'Stop Listening' : 'Start Listening'),
            ),
          ],
        ),
      ),
    );
  }
}
