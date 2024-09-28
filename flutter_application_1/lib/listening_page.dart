import 'package:flutter/material.dart';
// import 'dart:convert';
// import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'package:just_audio/just_audio.dart';
// import 'package:audio_service/audio_service.dart';
import 'package:flutter/services.dart';
import 'home_page_test.dart';
import 'package:mesh_gradient/mesh_gradient.dart';
import 'dart:math';
// import modules
import 'volume_utils.dart';
// import 'audio_controls.dart';
import 'volume_controller.dart';
import 'location_utils.dart';
import 'circle-animation.dart';
import 'homepage.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'break-prompt.dart';
import 'waveform-ani.dart';


class ListeningPage extends StatefulWidget {
  const ListeningPage({super.key, required this.title});

  final String title;

  @override
  State<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends State<ListeningPage> {

  late SpeechToText _speech;
  bool _isListening = false; // Listening to speech only when necessary
  String _text = "Press the button to start speaking"; // It isn't hardcoded because the text changes as we speak
  
  // initialize variables
  // elevation measuring related vars
  double? elevation;
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStreamSubscription;
  // audio player vars
  late AudioPlayer _audioPlayer;
  Duration? _totalAudioDuration;
  Duration _currentAudioPosition = Duration.zero;
  int _currentVolume = 0;

  // waveform animation related vars
  bool _isPlaying = false;

  bool _isNightTime() {
    //return true; //test
    final now = DateTime.now();
    final hour = now.hour;
    return hour >= 22 || hour < 8; // If any of these conditions is true then isnightime is true (its night time)
  }

  // create a global key to access the state of BreakPrompt in break-prompt.dart
  final GlobalKey<BreakPromptState> _breakPromptKey = GlobalKey<BreakPromptState>();

  late VolumeController _volumeController;
  // speed detection related vars
  bool isDeviceStatic = true; // init the app with the static mode
  IconData _iconMode = IconData(0xe1e1, fontFamily: 'MaterialIcons'); // the icon to be displayed that indicates the mode
  double speedInKmPerHour = 0.0;
  // gesture detection vars
  Offset? _horizontalDragStartPosition;
  Offset? _verticalDragStartPosition;
  // specify the songs in the playlist
  final _playlist = ConcatenatingAudioSource(
    children: [
      AudioSource.asset(
        'assets/audio/Stromae - Papaoutai Instrumental.mp3',
        tag: {'title': 'Papaoutai', 'type': 'upbeat'},
      ),
      AudioSource.asset(
        'assets/audio/c-minor-song.wav',
        tag: {'title': 'C minor song', 'type': 'sad'},
      ),
      AudioSource.asset(
        'assets/audio/eva.mp3',
        tag: {'title': 'Wake me up', 'type': 'upbeat'},
      ),
      AudioSource.asset(
        'assets/audio/sad.mp3',
        tag: {'title': 'Skinny love', 'type': 'sad'},
      ),
      AudioSource.asset(
        'assets/audio/the weeknd.mp3',
        tag: {'title': 'Missed you', 'type': 'sad'},
      ),
      AudioSource.asset(
        'assets/audio/I feel it.mp3',
        tag: {'title': 'I feel it coming', 'type': 'upbeat'},
      ),

    ],
  );

  Future<void> _initPlaylist() async {
      try {
        // Set LoopMode to `off`
        await _audioPlayer.setLoopMode(LoopMode.off);

        // Initialize the playlist and load it into the player
        //print('Setting audio source...');
        await _audioPlayer.setAudioSource(_playlist);
        print('Audio source set successfully');
      } catch (e) {
        print('Error initializing playlist: $e');
      }
  }

  @override
  void initState() {
    super.initState();
    _speech = SpeechToText(); // Speech will be initialized here
    _requestPermission();
    // Create an instance of VolumeController
    _volumeController = VolumeController(); 
    // Listen for volume changes
    _volumeController.listenForVolumeChanges((volume) {
      setState(() {
        _currentVolume = volume;
      });
    });
    // get the media volume level; troubleshooting function
    Future<void> _getVolume() async {
      int volume = await _volumeController.getVolume();
      setState(() {
        _currentVolume = volume;
      });
    }
    // Get the initial volume
    _getVolume();
    // Fetch the location and elevation data when the widget is initialized
    _startLocationUpdates();
    // create an instance of the audio player
    _audioPlayer = AudioPlayer();
    //print('Initializing playlist...');
    // init the player and log the media volume in the console
    _initPlaylist().then((_) {
      //print('Playlist initialized');
      _printCurrentMediaVolume();
    });

    // listen for updates in the audio timestamp
    _audioPlayer.durationStream.listen((duration) {
      //print('Total duration updated: $duration');
      setState(() {
        _totalAudioDuration = duration; // set the total duration of the track (e.g. the 3:56 in 0:03/3:56 below the song name)
        _printCurrentMediaVolume(); // print changes in the media volume level in the console
      });
    });

    _audioPlayer.positionStream.listen((position) {
      //print('Current position updated: $position');
      setState(() {
        _currentAudioPosition = position; // set the current timestamp in the track (e.g. the 0:03 in 0:03/3:56 below the song name)

      });
    });

      // Listen for when a track completes and move to the next one
    _audioPlayer.processingStateStream.listen((state) {
      //print('Processing state: $state');
      if (state == ProcessingState.completed) {
        _audioPlayer.seekToNext(); // move to the next track when a song finishes
        // Automatically skip sad songs after moving to the next one
        _skipSadSongs(isGoingForward: true);
        _audioPlayer.seek(Duration.zero, index: 0); // go back to the first song when the playlist ends
        
      }

      _audioPlayer.sequenceStateStream.listen((sequenceState) async {
        if (sequenceState != null) {
          var currentSource = sequenceState.currentSource;
          var tag = currentSource?.tag as Map<String, dynamic>?;

        // while (tag !=  null && tag['type'] ==  'sad' && _isNightTime()) { // For all the songs 
        //   print('Skipping sad song at night time');

        //   await _audioPlayer.seekToNext();

        //   // if (_swipeDirection == SwipeDirection.left) { // Need to implement being able to swipe and skip, detect which side 
        //   //   await _audioPlayer.seekToNext();
        //   // } 
        //   // else if (_swipeDirection == SwipeDirection.right) {
        //   //   await _audioPlayer.seekToPrevious();
        //   // }

        //   currentSource = _audioPlayer.sequenceState?.currentSource;
        //   tag = currentSource?.tag as Map<String, dynamic>?; // get tag of another song
          
        //   }
        }
      });
    });
  }

  void _skipSadSongs({bool isGoingForward = true}) async {
    await Future.delayed(Duration(milliseconds: 100)); // Small delay to ensure player state is updated
    var currentSource = _audioPlayer.sequenceState?.currentSource;
    var tag = currentSource?.tag as Map<String, dynamic>?;

    // Continue skipping if the current song is sad and it's night time
    while (tag != null && tag['type'] == 'sad' && _isNightTime()) {
      print('Skipping sad song: ${tag['title']} at night time');
      print('hour of night: ${DateTime.now().hour}');

      // Seek to the next song if moving forward, or the previous song if going backward
      // isGoingForward is used to distinguish between moving forward and backward in the playlist
      if (isGoingForward) {
        if (_audioPlayer.hasNext) {
          await _audioPlayer.seekToNext();
        } else {
          // If there is no next song, loop back to the first song
          await _audioPlayer.seek(Duration.zero, index: 0);
        }
      } else { // Handle swipes to the previous song here
        if (_audioPlayer.hasPrevious) {
          await _audioPlayer.seekToPrevious();
        } else {
          // If there is no previous song, go to the last song in the playlist
          await _audioPlayer.seek(Duration.zero, index: _playlist.sequence.length - 1);
        }
      }
      // Small delay to ensure the player updates the state after seeking
      await Future.delayed(Duration(milliseconds: 100));
      // Update currentSource and tag after seeking
      currentSource = _audioPlayer.sequenceState?.currentSource;
      tag = currentSource?.tag as Map<String, dynamic>?;
      print('Song skipped. Now at: ${_audioPlayer.sequenceState?.currentSource?.tag['title']}');
    }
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
    else if (command.toLowerCase() == "play the song") {
      _playSong();
    }
    else if (command.toLowerCase() == "increase the volume") {
      _volumeController.setMediaVolume(100);
    }
    else if (command.toLowerCase() == "lower the volume") {
      _volumeController.setMediaVolume(20);
    }
    else {
      print("Unrecognized command: $command");  // If nothing recognized
    }
  }

  void _playNextSong() { 
    _audioPlayer.seekToNext();
    print("Playing next song..."); // Might add functionality after, for now just printing (to know that the prompt was recognized)
  }
  void _playPreviousSong() {
    _audioPlayer.seekToPrevious();
    print("Playing previous song..");
  }
  void _pauseSong() {
    _audioPlayer.pause();
    print("Pausing the song...");
  }
  void _playSong() {
    _audioPlayer.play();
    print("Playing the song...");
  }

  void _onHorizontalDragStart(DragStartDetails details) {
    _horizontalDragStartPosition = details.globalPosition;
    print('Horizontal drag start position: $_horizontalDragStartPosition');
  }
  void _onVerticalDragStart(DragStartDetails details) {
    _verticalDragStartPosition = details.globalPosition;
    print('Vertical drag start position: $_verticalDragStartPosition');
  }
  // Function to handle swipe gestures
  void _onHorizontalDragEnd(DragEndDetails details) {
    if (details.primaryVelocity == null || _horizontalDragStartPosition == null) return; // Check if swipe velocity is null

    // Check if the drag started from near the left or right edges of the screen
    final screenWidth = MediaQuery.of(context).size.width;
    final startX = _horizontalDragStartPosition!.dx;

    // Define edge regions
    // horizontal drag is recognized if it starts from 30% of the screen edges
    final edgeThreshold = screenWidth * 0.30;

    if (startX > edgeThreshold && startX < screenWidth - edgeThreshold) {
      // Ignore drags not starting near the left or right edges
      // print('drag started from the top or bottom of the screen');
      return;
    }

    // Reset the drag start position after handling
    print('reseting dragStartPosition from onHorizontalDragEnd');
    _horizontalDragStartPosition = null;

    // get the song index and length of playlist
    final currentIndex = _audioPlayer.currentIndex;
    final totalPlaylistSongs = _playlist.sequence.length;
    
    // on swipe from right to left (next song)
    if (details.primaryVelocity! < 0) {
      // if it is the last song of the playlist, go to the first one
      if (currentIndex == totalPlaylistSongs - 1) {
        _audioPlayer.seek(Duration.zero, index: 0); // if it is the end of the playlist, go back to the first song
      }
      else {
      // Move to next song 
         _audioPlayer.seekToNext();
      }
      // After seeking, check if the next song is sad and skip it if necessary
      _skipSadSongs(isGoingForward: true);
    }  else if (details.primaryVelocity! > 0) {
      _audioPlayer.seekToPrevious();
      // After seeking, check if the previous song is sad and skip it if necessary
      _skipSadSongs(isGoingForward: false);
  }
}

  void _onVerticalDragEnd(DragEndDetails details){

    if (_verticalDragStartPosition == null) {
      print(' Vertical Drag start position is null; ignoring drag.');
      return; // Ignore incomplete drags
    }
    if (_verticalDragStartPosition != null) {
      // Calculate the end position
      Offset endPosition = details.globalPosition;

      // Calculate the change in position
      double dx = endPosition.dx - _verticalDragStartPosition!.dx; // Horizontal change
      double dy = endPosition.dy - _verticalDragStartPosition!.dy; // Vertical change

      // Calculate the angle of the drag
      double angle = atan2(dy, dx) * (180 / pi); // Convert radians to degrees

      // Define the angle threshold for a nearly vertical swipe
      const double angleThreshold = 6; // Allowable deviation from vertical

      print('Angle of drag: $angle');

      // Check if the swipe is primarily upward and within the angle threshold
      if (angle < -90 + angleThreshold && angle > -90 - angleThreshold) {
        // Navigate to home page only if drive mode is disabled
        if (isDeviceStatic) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HomePageReal()),
          );
        }
      } else {
        print('angle of drag is not straight enough to go to the home page');
      }
      
      // Reset vertical drag position after handling
      _verticalDragStartPosition = null;
    }
  }

  // Function to handle double-tap gesture
  void _onDoubleTap() {
    // On double tap pause and/or resume the song
    if (_audioPlayer.playing) {
      _audioPlayer.pause();
      setState(() {
        _isPlaying = false;
      });
    } else {
      _audioPlayer.play();
      _isPlaying = true;
    }
  }


  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  
  void _showBreakPrompt() {
    if (_breakPromptKey.currentState != null) {
      _breakPromptKey.currentState!.showWarningOverlay();
    }
  }

  void _startLocationUpdates() {
    final LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // every 50 meters the location will update
    );

    _positionStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (Position? position) async {
        if (position != null) {
          print('Location fetched: Lat=${position.latitude}, Lon=${position.longitude}');
          double? currentElevation = await getElevation(position.latitude, position.longitude);
          print('Elevation fetched: $currentElevation');

          // get the speed at which the device is moving
          double speedInMetersPerSecond = position.speed; // Speed in meters per second
          speedInKmPerHour = speedInMetersPerSecond * 3.6; // Convert to km/h

          // if (speedInKmPerHour > 1) {
          //   print('The device is moving faster than 1 km/h');
          //   isDeviceStatic = false; // enter drive mode
          //   _iconMode = IconData(0xe1d7, fontFamily: 'MaterialIcons');
          // } else {
          //   print('The device is moving slower than 1 km/h');
          //   isDeviceStatic = true; // enter drive mode
          //   _iconMode = IconData(0xe1e1, fontFamily: 'MaterialIcons');
          // }



          if (currentElevation != null) {
            // set volume based on elevation
            if (currentElevation > 20) {
              print('Lowering volume to 20%');
              //_audioPlayer.setVolume(0.2); // reduce volume to 30% if the area is high -> dangerous
              _volumeController.setMediaVolume(30);
            }
            else{
              print('Setting volume to 80%');
              //_audioPlayer.setVolume(1.0); // set to normal volume in safe zones
              _volumeController.setMediaVolume(80);
            }
          }

          // setState(() {
          //   _currentPosition = position;
          //   elevation = currentElevation;
          // });
          
          // Check if speed exceeds the threshold to enter/exit drive mode
          setState(() {
            if (speedInKmPerHour > 5) {
              print('The device is moving faster than 5 km/h');
              isDeviceStatic = false; // Not static, enter drive mode
              _iconMode = IconData(0xe1d7, fontFamily: 'MaterialIcons'); // Car icon
              // trigger the break prompt
              _showBreakPrompt();
            } else {
              print('The device is moving slower than 5 km/h');
              isDeviceStatic = true; // Static, exit drive mode
              _iconMode = IconData(0xe1e1, fontFamily: 'MaterialIcons'); // Default icon
            }

            // Update the current position and elevation
            _currentPosition = position;
            elevation = currentElevation;
          });
        }
      },
    );
  }

//   bool _isVoiceCommandActive = false;
//  void _toggleTextField() {
//     setState(() {
//       _isVoiceCommandActive = !_isVoiceCommandActive; // Toggle visibility of TextField/activation of the voice command
//     });
//   }

  String _formatAudioDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    

    // Define gradient points based on the elevation
    List<MeshGradientPoint> gradientPoints = elevation != null && elevation! > 20
      ? [
        // Red-toned gradient for high elevation
        // black color on the edges
        MeshGradientPoint(
          position: const Offset(0.3, 0.3),
          color: const Color(0xFF000000), // ex color:  0xFF170107, 0.4, 0.3
        ),
        MeshGradientPoint(
          position: const Offset(0.2, 0.9),
          color: const Color(0xFF000000), // 0xFF170107, 0.7, 0.4
        ),
        MeshGradientPoint(
          position: const Offset(0.6, 0.4),
          color: const Color(0xFF000000), // ex color:  0xFF170107, 0.4, 0.3
        ),
        MeshGradientPoint(
          position: const Offset(0.7, 0.9),
          color: const Color(0xFF000000), // 0xFF170107, 0.7, 0.4
        ),
        // red color in the off-center
        MeshGradientPoint(
          position: const Offset(0.5, 0.6),
          color: const Color(0xFF170107), // 0xFF800E13, 0.2, 0.9
        ),  
        ]
      : [
        // Default gradient for low elevation and null elevation
        // black color on the edges
        MeshGradientPoint(
          position: const Offset(0.3, 0.3),
          color: const Color(0xFF000000), // ex color:  0xFF170107, 0.4, 0.3
        ),
        MeshGradientPoint(
          position: const Offset(0.2, 0.9),
          color: const Color(0xFF000000), // 0xFF170107, 0.7, 0.4
        ),
        MeshGradientPoint(
          position: const Offset(0.6, 0.4),
          color: const Color(0xFF000000), // ex color:  0xFF170107, 0.4, 0.3
        ),
        MeshGradientPoint(
          position: const Offset(0.7, 0.9),
          color: const Color(0xFF000000), // 0xFF170107, 0.7, 0.4
        ),
        // purple color in the off-center
        MeshGradientPoint(
          position: const Offset(0.5, 0.6),
          color: const Color(0xFF0C0014), //  , 0xFF190028, light - 0xFF3A015C
        ),
        ];

    return GestureDetector(
      onHorizontalDragStart: _onHorizontalDragStart, // check the starting position of the drag
      onVerticalDragStart: _onVerticalDragStart,
      onHorizontalDragEnd: _onHorizontalDragEnd, // swipe gesture detection
      onDoubleTap: _onDoubleTap, // double tap gesture detection
      onVerticalDragEnd: _onVerticalDragEnd, // drag up gesture detection
      onVerticalDragUpdate: (DragUpdateDetails details) {
        // Track drag movement
        print('Vertical drag update position: ${details.globalPosition}');
      },
      child: Scaffold(
        backgroundColor: Colors.black, // fallback color 
        body: Stack(
          children: [
            // mesh gradient background
            Positioned.fill(
              child: MeshGradient(
                points: gradientPoints,
                options: MeshGradientOptions(),
              ),
            ),
            // position the mode(drive/static) at the top-right corner of the screen
            Positioned(
              top: 50, // Distance from the top
              right: 10, // Distance from the right
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,  // Align content to the right
                children: [
                  const Text(
                    'Mode',
                    style: TextStyle(
                      color: Color(0xC9FFFFFF),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Icon(
                    _iconMode,
                    size: 30.0,
                    color: const Color(0xC9FFFFFF),
                  ),
                ],
              ),
            ),
            // page content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 50),

                  // Align(
                  //   alignment: Alignment.centerRight,
                  //   child: Padding(
                  //     padding: EdgeInsets.only(right: 10.0),
                  //     child: Column(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         const Text(
                  //           'Mode',
                  //           style: TextStyle(
                  //             color: Color(0xBCFFFFFF),
                  //           ),
                  //         ),
                  //         const SizedBox(height: 8),
                  //         Icon(
                  //           _iconMode,
                  //           size: 30.0,
                  //           color: const Color(0xBCFFFFFF),
                  //         ),
                  //       ]
                  //     ),
                  //   ),
                  // ),


                  // container with the song's title and timestamp
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      StreamBuilder<SequenceState?>(
                      stream: _audioPlayer.sequenceStateStream,
                      builder: (context, snapshot) {
                        final state = snapshot.data;
                        if (state == null) {
                          print('SequenceState is null');
                          return const SizedBox(); // no track loaded
                        }
                        
                        if (state?.sequence.isEmpty ?? true) {
                          print('Sequence is empty');
                          return const SizedBox(); // no songs in playlist
                        }
                        final currentSource = state.currentSource;
                        // if (currentSource == null) {
                        //   print('No current source available');
                        //   return const Text('No source available');
                        // }
                        if (currentSource?.tag == null || currentSource!.tag is! Map<String, dynamic>) {
                          // if no tag or invalid formatting display a message
                          return const Text(
                            'No title available',
                            style: TextStyle(
                              fontSize: 24,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        }
                          
                        // get title from tag
                        final title = (currentSource!.tag as Map<String, dynamic>)['title'] as String;
                        return Text(
                          title,
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        );
                      },
                      ),
                    
                      // display the timestamp in the audio and its total duration
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          '${_formatAudioDuration(_currentAudioPosition)} / ${_formatAudioDuration(_totalAudioDuration ?? Duration.zero)}',
                          style: const TextStyle(fontSize: 18, color: Color(0xC9FFFFFF)),
                        ),
                      ),
                    ]
                  ),

                  const SizedBox(height: 20),

                  Stack(
                    alignment: Alignment.center, // Ensure the Stack itself is centered
                    children: [
                      // Ensure PulsatingCircles stays centered
                      Align(
                        alignment: Alignment.center,
                        child: PulsatingCircles(elevation: elevation),
                      ),
                      
                      // Center the MusicVisualizer inside the PulsatingCircles
                      Align(
                        alignment: Alignment.center,
                        child: MusicVisualizer(isPlaying: _isPlaying),
                      ),
                    ],
                  ),
      
                  

                  // BreakPrompt(isDeviceStatic: isDeviceStatic),

                  // WarningScreen(),

                  BreakPrompt(
                    key: _breakPromptKey,  // Pass the key here
                    isDeviceStatic: isDeviceStatic,
                  ),
      
                  // display the play and pause audio controls
                  // Controls(audioPlayer: _audioPlayer),
      
                  // display the coords
                  // _currentPosition == null
                  //   ? CircularProgressIndicator() // Show loading indicator while fetching location
                  //   : Column(
                  //       mainAxisAlignment: MainAxisAlignment.center,
                  //       children: [
                  //         // if (_currentPosition != null)
                  //         //   Text(
                  //         //       "Current Position: \nLatitude: ${_currentPosition!.latitude}, \nLongitude: ${_currentPosition!.longitude}"
                  //         //   ),
                  //         if (elevation != null)
                  //           Text("Elevation: ${elevation} meters",
                  //           style: const TextStyle(
                  //               color: Colors.white,
                  //             )
                  //           ),
                  //         if (elevation == null && _currentPosition != null)
                  //           Text("Error fetching elevation data"),
                  //       ],
                  //     ),
        
                  const SizedBox(height: 100),
      
      
                  // Text('Current Volume: $_currentVolume',
                  // style: const TextStyle(
                  //   color: Colors.white,)
                  // ),

                  // Text(
                  //   'Current speed: ${speedInKmPerHour.toStringAsFixed(2)} km/h',
                  //   style: const TextStyle(
                  //   color: Colors.white,
                  // ),
                  // ),

                  IconButton(
                    icon: Icon(Icons.mic, size: 50, color: _isListening ? Colors.purple : Colors.white,), //Activating of the voice command (hide, unhide)
                    onPressed: _listen,
                  ),

                if (_isListening)
                  TextField(
                    controller: TextEditingController(text:_text), // Display what is being said, being updated all the time
                    maxLines: null,
                    style: const TextStyle(color: Colors.white), // Change text color to white
                    decoration: InputDecoration(
                      border: OutlineInputBorder(borderSide: const BorderSide(color: Colors.white), // Set border color to white
                      ),
                    ),
                  ),
                
                  // const SizedBox(height: 20),
      
                  // mock button to the home page to test the drive mode detection
                  // SizedBox(
                  //   width: 200,
                  //   height: 50,
                  //   child: ElevatedButton(
                  //     onPressed: isDeviceStatic
                  //       ? () {
                  //       Navigator.push(
                  //         context, 
                  //         MaterialPageRoute(builder: (context) => HomePageTest())
                  //       );
                  //     }
                  //     : null, // if drive mode is enabled, disable the button
                  //     child: Text('Home')
                  //   )
                  // )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

void _printCurrentMediaVolume() async {
  final volume = await VolumeUtils.getMediaVolume();
  print('Current media volume: $volume');
}