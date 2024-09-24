//import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
// import 'package:google_ml_kit/google_ml_kit.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
// import 'package:audioplayers/audioplayers.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';

// Initializing the face detector from Ml Kit used https://pub.dev/packages/google_ml_kit
final FaceDetector faceDetector = GoogleMlKit.vision.faceDetector(
   FaceDetectorOptions (
    enableClassification: true, // Eyes open or closed
    )
);

Future<void> detectFaces(XFile imageFile) async {
  final inputImage = InputImage.fromFilePath(imageFile.path);
  final List<Face> faces = await faceDetector.processImage(inputImage); // Process the image taken

  if (faces.isEmpty) { // If no faces found
      print('No faces detected. Stop the car and get some rest!');  // Assume the driver fell asleep - show warning

    } else { // If face found
        print('Face detected. Wishing you a pleasant drive.'); // Print in the console whether it detected the face or not - it only manages to do so in vertical 
          
          /// Access the both eyes open probability
          for (Face face in faces) {
            final double? leftEyeOpenProbability = face.leftEyeOpenProbability;
            final double? rightEyeOpenProbability = face.rightEyeOpenProbability;

            if (leftEyeOpenProbability != null && rightEyeOpenProbability != null) { // If both probs are available
              print('Left eye open probability: $leftEyeOpenProbability'); // Printing the data just for extra info
              print('Right eye open probability: $rightEyeOpenProbability');

            if (leftEyeOpenProbability <= 0.6 && rightEyeOpenProbability <= 0.6) { // Less than 0.6 probably means they have eyes closed according to docs
              print('Both eyes are likely closed or partially closed. You should take a break! You are falling asleep.');
            } else {
              print('Eyes are open and active.'); // No issue, continue driving
            }
          } else {
            print('Eye open probability information not available'); // Display when the google ml kit doesnt access eyes
          }    
        }  
    }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final cameras = await availableCameras(); // Look for cameras (front and back)

  final frontCamera = cameras.firstWhere(
    (camera) => camera.lensDirection == CameraLensDirection.front, // Camera we want to use is in the front so change lens direction and make it the initial 
    orElse: () => cameras.first, // If front not found then go back to the back camera
  );

  runApp(
    MaterialApp(
      theme: ThemeData.dark(), // Display the screen with the camera
      home: TakePictureScreen(camera: frontCamera),
    ),
  );
}

// The screen that displays the camera chosen (front in our case)
class TakePictureScreen extends StatefulWidget {
  const TakePictureScreen({
    super.key,
    required this.camera,
  });

  final CameraDescription camera; // Holds description of the camera to be used in the widget 

  @override
  TakePictureScreenState createState() => TakePictureScreenState();
}

class TakePictureScreenState extends State<TakePictureScreen> {
  late CameraController _controller; // Initialize controller to manage the hardware (camera) to be able to take pictures
  late Future<void> _initializeControllerFuture; // Will be used later but needs to be initalized before, will hold future result

  @override
  void initState() {
    super.initState();
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium, // Pick the clarity of image
    );

    _initializeControllerFuture = _controller.initialize(); // Prepare camera for use
  }

  // @override
  // void dispose() {
  //   _controller.dispose(); // Closes the camera
  //   super.dispose();
  // }

// UI of the face detection with appbar, display of the camera preview 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detect the face')),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) { // If the connection with the camera is done (initialization is complete), display the preview
            return CameraPreview(_controller);
          } else {
            return const Center(child: CircularProgressIndicator()); // If still loading show the progress indicator
          }
        },
      ),
      floatingActionButton: FloatingActionButton( // Button to take the picture
        onPressed: () async {
          try {
            await _initializeControllerFuture; // Wait until the camera is ready

            final image = await _controller.takePicture(); // Takes a picture, waits to complete and the result is xfile 

            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => DisplayPictureScreen( // Open in a new page
                  imagePath: image.path, // Image taken becomes the image path for the displaying of the image
                ),
              ),
            );
          } catch (e) {
            print(e); // Print errors that took place when we were taking the picture
          }
        },
        child: const Icon(Icons.camera_alt), // Simply display a camera icon in the button
      ),
    );
  }
}

class DisplayPictureScreen extends StatefulWidget {
  final String imagePath; // Accessing the image path (image that we took)

  const DisplayPictureScreen({super.key, required this.imagePath});

  @override
  _DisplayPictureScreenState createState() => _DisplayPictureScreenState();
}
class _DisplayPictureScreenState extends State<DisplayPictureScreen> {
  late Future<void> _detectFacesFuture; // The faces will be detected in the image later

  @override
  void initState() {
    super.initState();
    _detectFacesFuture = _detectFaces(widget.imagePath); // Now we process the image using function from the top
  }

  Future<void> _detectFaces(String imagePath) async {
    await detectFaces(XFile(imagePath)); // calls the detectFaces function, passing an XFile created from the imagePath, Xfile comes from the camera package, needed for the photo just taken
  }

// Build the UI of the app, display the picture taken 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Display result')),

      body: FutureBuilder<void>( // It builds content based on the state of face detecting from image
        future: _detectFacesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasError) {
              return Center(child: Text('Error detecting faces: ${snapshot.error}')); // Display error
            } else {
              return Column(
                children: [
                  Image.file(File(widget.imagePath)), // Display the image after being taken AND detected face
                ],
              );
            }
          } else {
            return const Center(child: CircularProgressIndicator()); // Display the loading stage as it can take some time
          }
        },
      ),
    );
  }
}