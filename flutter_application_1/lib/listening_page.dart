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
// import modules
import 'volume_utils.dart';
import 'audio_controls.dart';
import 'volume_controller.dart';
import 'location_utils.dart';


class ListeningPage extends StatefulWidget {
  const ListeningPage({super.key, required this.title});

  final String title;

  @override
  State<ListeningPage> createState() => _ListeningPageState();
}

class _ListeningPageState extends State<ListeningPage> {
  
  // initialize variables
  double? elevation;
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStreamSubscription;
  late AudioPlayer _audioPlayer;
  Duration? _totalAudioDuration;
  Duration _currentAudioPosition = Duration.zero;
  int _currentVolume = 0;
  late VolumeController _volumeController;
  // speed detection related vars
  bool _isDriveModeDisabled = true;
  IconData _iconMode = IconData(0xe1e1, fontFamily: 'MaterialIcons'); // the icon to be displayed that indicates the mode
  double speedInKmPerHour = 0.0;
  final _playlist = ConcatenatingAudioSource(
    children: [
      AudioSource.asset(
        'assets/audio/Stromae - Papaoutai Instrumental.mp3',
        tag: {'title': 'Papaoutai'},
      ),
      AudioSource.asset(
        'assets/audio/c-minor-song.wav',
        tag: {'title': 'C minor song'},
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
    // Create an instance of VolumeController
    _volumeController = VolumeController(); 
    // Listen for volume changes
    _volumeController.listenForVolumeChanges((volume) {
      setState(() {
        _currentVolume = volume;
      });
    });
    // to add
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
    _audioPlayer = AudioPlayer();
    //print('Initializing playlist...');
    _initPlaylist().then((_) {
      //print('Playlist initialized');
      _printCurrentMediaVolume();
    });

    // listen for updates in the audio timestamp
    _audioPlayer.durationStream.listen((duration) {
      //print('Total duration updated: $duration');
      setState(() {
        _totalAudioDuration = duration;
        _printCurrentMediaVolume();
      });
    });

    _audioPlayer.positionStream.listen((position) {
      //print('Current position updated: $position');
      setState(() {
        _currentAudioPosition = position;
      });
    });

      // Listen for when a track completes and move to the next one
    _audioPlayer.processingStateStream.listen((state) {
      //print('Processing state: $state');
      if (state == ProcessingState.completed) {
        //print('Track completed, moving to the next track');
        _audioPlayer.seekToNext(); // Automatically move to the next track
      }
    });
  }



  @override
  void dispose() {
    _positionStreamSubscription?.cancel();
    _audioPlayer.dispose();
    super.dispose();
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

          if (speedInKmPerHour > 5) {
            print('The device is moving faster than 5 km/h');
            _isDriveModeDisabled = false; // enter drive mode
            _iconMode = IconData(0xe1d7, fontFamily: 'MaterialIcons');
            // You can perform actions here when the speed exceeds 5 km/h
          } else {
            print('The device is moving slower than 5 km/h');
            _isDriveModeDisabled = true; // enter drive mode
            _iconMode = IconData(0xe1e1, fontFamily: 'MaterialIcons');
          }

          if (currentElevation != null) {
            // set volume based on elevation
            if (currentElevation > 20) {
              print('Lowering volume to 20%');
              //_audioPlayer.setVolume(0.2); // reduce volume to 20% if the area is high -> dangerous
              _volumeController.setMediaVolume(20);
            }
            else{
              print('Setting volume to 80%');
              //_audioPlayer.setVolume(1.0); // set to normal volume in safe zones
              _volumeController.setMediaVolume(80);
            }
          }

          setState(() {
            _currentPosition = position;
            elevation = currentElevation;
          });
        }
      },
    );
  }

  String _formatAudioDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    // change the background color based on the elevation
    //Color backgroundColor = Colors.purple; // default
    // if (elevation != null && elevation! > 20) {
    //   backgroundColor = Colors.red;
    // }
    // Define gradient points based on the elevation
    List<MeshGradientPoint> gradientPoints = elevation != null && elevation! > 20
      ? [
        // Red-toned gradient for high elevation
        MeshGradientPoint(
          position: const Offset(0.2, 0.6),
          color: const Color(0xFF250902),
        ),
        MeshGradientPoint(
          position: const Offset(0.4, 0.5),
          color: const Color(0xFF38040E),
        ),
        MeshGradientPoint(
          position: const Offset(0.7, 0.4),
          color: const Color(0XFF640D14),
        ),
        MeshGradientPoint(
          position: const Offset(0.4, 0.9),
          color: const Color(0xFF800E13),
        ),
        ]
      : [
        // Default gradient
        MeshGradientPoint(
          position: const Offset(0.2, 0.6),
          color: const Color(0xFF11001C),
        ),
        MeshGradientPoint(
          position: const Offset(0.4, 0.5),
          color: const Color(0xFF190028),
        ),
        MeshGradientPoint(
          position: const Offset(0.7, 0.4),
          color: const Color(0xFF220135),
        ),
        MeshGradientPoint(
          position: const Offset(0.4, 0.9),
          color: const Color(0xFF32004F),
        ),
        ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Stack(
        children: [
          // mesh gradient background
          Positioned.fill(
            child: MeshGradient(
              points: gradientPoints,
              options: MeshGradientOptions(),
            ),
          ),
          // page content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                
                _currentPosition == null
                    ? CircularProgressIndicator() // Show loading indicator while fetching location
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_currentPosition != null)
                            Text(
                                "Current Position: \nLatitude: ${_currentPosition!.latitude}, \nLongitude: ${_currentPosition!.longitude}"),
                          if (elevation != null)
                            Text("Elevation: ${elevation} meters"),
                          if (elevation == null && _currentPosition != null)
                            Text("Error fetching elevation data"),
                        ],
                      ),
        
                      const SizedBox(height: 20),
        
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
                          if (currentSource == null) {
                            print('No current source available');
                            return const Text('No source available');
                          }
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
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
        
                      // display the play and pause audio controls
                      Controls(audioPlayer: _audioPlayer),
        
                      Text('Current Volume: $_currentVolume'),
        
                      Text(
                        'Current speed: ${speedInKmPerHour.toStringAsFixed(2)} km/h'
                      ),
        
                      Row(
                        children: [
                          Text('Mode: '),
        
                          Icon(
                            _iconMode,
                            size: 80.0,
                            color: Colors.black,
                          )
                        ],
                      ),
        
                      // mock button to the home page to test the drive mode detection
                      SizedBox(
                        width: 200,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isDriveModeDisabled
                           ? () {
                            Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (context) => HomePageTest())
                            );
                          }
                          : null, // if drive mode is enabled, disable the button
                          child: Text('Home')
                        )
                      )
              ],
            ),
          )
        ],
        // ],Container(
        //   // color: backgroundColor, // change the background color dynamically based on elevation        ),
        //   child: Center(
        //     child: Column(
        //       mainAxisAlignment: MainAxisAlignment.center,
        //       children: [
                
        //         _currentPosition == null
        //             ? CircularProgressIndicator() // Show loading indicator while fetching location
        //             : Column(
        //                 mainAxisAlignment: MainAxisAlignment.center,
        //                 children: [
        //                   if (_currentPosition != null)
        //                     Text(
        //                         "Current Position: \nLatitude: ${_currentPosition!.latitude}, \nLongitude: ${_currentPosition!.longitude}"),
        //                   if (elevation != null)
        //                     Text("Elevation: ${elevation} meters"),
        //                   if (elevation == null && _currentPosition != null)
        //                     Text("Error fetching elevation data"),
        //                 ],
        //               ),
        
        //               const SizedBox(height: 20),
        
        //               StreamBuilder<SequenceState?>(
        //                 stream: _audioPlayer.sequenceStateStream,
        //                 builder: (context, snapshot) {
        //                   final state = snapshot.data;
        //                   if (state == null) {
        //                     print('SequenceState is null');
        //                     return const SizedBox(); // no track loaded
        //                   }
                          
        //                   if (state?.sequence.isEmpty ?? true) {
        //                     print('Sequence is empty');
        //                     return const SizedBox(); // no songs in playlist
        //                   }
        //                   final currentSource = state.currentSource;
        //                   if (currentSource == null) {
        //                     print('No current source available');
        //                     return const Text('No source available');
        //                   }
        //                   if (currentSource?.tag == null || currentSource!.tag is! Map<String, dynamic>) {
        //                     // if no tag or invalid formatting display a message
        //                     return const Text(
        //                       'No title available',
        //                       style: TextStyle(
        //                         fontSize: 24,
        //                         color: Colors.white,
        //                         fontWeight: FontWeight.bold,
        //                       ),
        //                     );
        //                   }
        
        //                   // get title from tag
        //                   final title = (currentSource!.tag as Map<String, dynamic>)['title'] as String;
        //                   return Text(
        //                     title,
        //                     style: const TextStyle(
        //                       fontSize: 24,
        //                       color: Colors.white,
        //                       fontWeight: FontWeight.bold,
        //                     ),
        //                     textAlign: TextAlign.center,
        //                   );
        //                 },
        //               ),
        //               // display the timestamp in the audio and its total duration
        //               Padding(
        //                 padding: const EdgeInsets.all(8.0),
        //                 child: Text(
        //                   '${_formatAudioDuration(_currentAudioPosition)} / ${_formatAudioDuration(_totalAudioDuration ?? Duration.zero)}',
        //                   style: TextStyle(fontSize: 18, color: Colors.white),
        //                 ),
        //               ),
        
        //               // display the play and pause audio controls
        //               Controls(audioPlayer: _audioPlayer),
        
        //               Text('Current Volume: $_currentVolume'),
        
        //               Text(
        //                 'Current speed: ${speedInKmPerHour.toStringAsFixed(2)} km/h'
        //               ),
        
        //               Row(
        //                 children: [
        //                   Text('Mode: '),
        
        //                   Icon(
        //                     _iconMode,
        //                     size: 80.0,
        //                     color: Colors.black,
        //                   )
        //                 ],
        //               ),
        
        //               // mock button to the home page to test the drive mode detection
        //               SizedBox(
        //                 width: 200,
        //                 height: 50,
        //                 child: ElevatedButton(
        //                   onPressed: _isDriveModeDisabled
        //                    ? () {
        //                     Navigator.push(
        //                       context, 
        //                       MaterialPageRoute(builder: (context) => HomePageTest())
        //                     );
        //                   }
        //                   : null, // if drive mode is enabled, disable the button
        //                   child: Text('Home')
        //                 )
        //               )
        //       ],
        //     ),
        //   ),
        // ),
      ),
    );
  }
}

void _printCurrentMediaVolume() async {
  final volume = await VolumeUtils.getMediaVolume();
  print('Current media volume: $volume');
}