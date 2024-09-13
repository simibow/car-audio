import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'package:just_audio/just_audio.dart';

void main() {
  runApp(const MyApp());
}

/// Determine the current position of the device.
///
/// When the location services are not enabled or permissions
/// are denied the `Future` will return an error.
Future<Position> _determinePosition() async {
  bool serviceEnabled;
  LocationPermission permission;

  // Test if location services are enabled.
  serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    return Future.error('Location services are disabled.');
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied');
    }
  }
  
  if (permission == LocationPermission.deniedForever) {
    // Permissions are denied forever, handle appropriately. 
    return Future.error(
      'Location permissions are permanently denied, we cannot request permissions.');
  } 

  // When we reach here, permissions are granted and we can
  // continue accessing the position of the device.
  return await Geolocator.getCurrentPosition();
}

Future<double?> getElevation(double lat, double lon) async {
  final url = 'https://api.open-elevation.com/api/v1/lookup?locations=$lat,$lon';
  
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final jsonResponse = json.decode(response.body);
    if (jsonResponse['results'] != null && jsonResponse['results'].isNotEmpty) {
      return jsonResponse['results'][0]['elevation'];
    }
  }
  return null; // Return null if no elevation data found
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car audio',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Car audio listening page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  
  double? elevation;
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStreamSubscription;
  late AudioPlayer _audioPlayer;


  @override
  void initState() {
    super.initState();
    // Fetch the location and elevation data when the widget is initialized
    _startLocationUpdates();
    _audioPlayer = AudioPlayer()..setAsset('assets/audio/Stromae - Papaoutai Instrumental.mp3');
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
      distanceFilter: 50, // every 50 meters the location will update
    );

    _positionStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
      (Position? position) async {
        if (position != null) {
          print('Location fetched: Lat=${position.latitude}, Lon=${position.longitude}');
          double? currentElevation = await getElevation(position.latitude, position.longitude);
          print('Elevation fetched: $currentElevation');

          setState(() {
            _currentPosition = position;
            elevation = currentElevation;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // change the background color based on the elevation
    Color backgroundColor = Colors.purple; // default
    if (elevation != null && elevation! > 20) {
      backgroundColor = Colors.red;
    }
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Container(
        color: backgroundColor, // change the background color dynamically based on elevation
        child: Center(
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
                    Controls(audioPlayer: _audioPlayer),
            ],
          ),
                // Controls(audioPlayer: _audioPlayer),
                // ]
        ),
      ),
    );
  }
}

class Controls extends StatelessWidget {
  const Controls({
    super.key,
    required this.audioPlayer,
  });

  final AudioPlayer audioPlayer;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<PlayerState>(
      stream: audioPlayer.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final processingState = playerState?.processingState;
        final playing = playerState?.playing;
        if (!(playing ?? false)) {
          return IconButton(
            onPressed: audioPlayer.play,
            iconSize: 80,
            color: Colors.white,
            icon: const Icon(Icons.play_arrow_rounded),
          );
        }
        else if (processingState != ProcessingState.completed) {
          return IconButton(
            onPressed: audioPlayer.pause,
            iconSize: 80,
            color: Colors.white,
            icon: const Icon(Icons.pause_rounded),
          );
        }
        return const Icon(
          Icons.play_arrow_rounded,
          size: 80,
          color: Colors.white,
        );
      }
    );
  }
}
