import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';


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
    // Location services are not enabled don't continue
    // accessing the position and request users of the 
    // App to enable the location services.
    return Future.error('Location services are disabled.');
  }

  permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      // Permissions are denied, next time you could try
      // requesting permissions again (this is also where
      // Android's shouldShowRequestPermissionRationale 
      // returned true. According to Android guidelines
      // your App should show an explanatory UI now.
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
  Position? currentPosition;

  Future<void> _getLocationAndElevation() async {
    try {
      print("Getting location...");
      // Get the current position of the device
      Position position = await _determinePosition();
      print("Location fetched: Lat=${position.latitude}, Lon=${position.longitude}");

      // Use the latitude and longitude from the current position to get the elevation
      double? currentElevation = await getElevation(position.latitude, position.longitude);
      print("Elevation fetched: $currentElevation");

      // Update the state with the position and elevation
      setState(() {
        currentPosition = position;
        elevation = currentElevation;
      });
    } catch (error) {
      print("Error occurred in getLocationAndElevation: $error");
      setState(() {
        elevation = null;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    // Fetch the location and elevation data when the widget is initialized
    _getLocationAndElevation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      // body: FutureBuilder<double?>(
      //   // gets the elevation for a location in Eindhoven
      //   future: getElevation(), // 51.469999070585565, 5.424758298853781
      //   builder: (context, snapshot) {
      //     if (snapshot.connectionState == ConnectionState.waiting) {
      //       return CircularProgressIndicator();
      //     } else if (snapshot.hasData) {
      //       return Text("Elevation: ${snapshot.data} meters");
      //     } else {
      //       return Text("Error fetching elevation data");
      //     }
      //   },
      // ),
      body: Center(
        child: currentPosition == null
            ? CircularProgressIndicator() // Show loading indicator while fetching location
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (currentPosition != null)
                    Text(
                        "Current Position: \nLatitude: ${currentPosition!.latitude}, \nLongitude: ${currentPosition!.longitude}"),
                  if (elevation != null)
                    Text("Elevation: ${elevation} meters"),
                  if (elevation == null && currentPosition != null)
                    Text("Error fetching elevation data"),
                ],
              ),
      ),
    );
  }
}
