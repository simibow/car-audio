import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceCommandSystem extends StatefulWidget {
  @override
  _VoiceCommandSystemState createState() => _VoiceCommandSystemState();
}

class _VoiceCommandSystemState extends State<VoiceCommandSystem> {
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
        setState(() => _isListening = true); // If speech available then start listening
        _speech.listen(
          onResult: (result) {
            setState(() {
              _text = result.recognizedWords; // The speech is then printed in the same text field
              _handleVoiceCommand(_text); // Recognize prompts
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

    // Recognize and handle specific voice commands with specific prompts
  void _handleVoiceCommand(String command) {
    if (command.toLowerCase() == "play next song") {
      _playNextSong(); // If the certain command is given then perform function
    } 
    else if (command.toLowerCase() == "pause the song") {
      _pauseSong();
    } 
    else if (command.toLowerCase() == "play previous song") {
      _playPreviousSong();
    }
    else {
      print("Unrecognized command: $command");  // If nothing recognized
    }
  }

  void _playNextSong() { 
    print("Playing next song..."); // Might add functionality after, for now just printing (to know that the prompt was recognized)
  }
  void _playPreviousSong() {
    print("Playing previous song..");
  }
  void _pauseSong() {
    print("Pausing the song...");
  }

// Build the UI
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
          centerTitle: true,
          title: const Text(
            'THE APP',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
            
          ),  
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop(); // Navigate back to the previous page
          },
        ),      
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2A030E),  Color(0xFF3A105C),], // Corrected color format
            stops: [0.0, 1.0],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: <Widget>[
              TextField(
                controller: TextEditingController(text: _text), // Display what is being said, being updated all the time
                maxLines: null,
                style: const TextStyle(color: Colors.white), // Change text color to white

                decoration: InputDecoration(
                  border: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white), // Set border color to white
                  ),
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
      ),
    );
  }
}
