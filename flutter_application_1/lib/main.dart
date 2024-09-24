import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:speech_to_text/speech_to_text.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'speechText.dart';
import 'dart:io';

//import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
// import 'package:google_ml_kit/google_ml_kit.dart';
// import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
// import 'package:audioplayers/audioplayers.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'dart:async';
// import 'homepage.dart';
// import 'dart:io';
import 'listening_page.dart';

// void main() {
//   runApp(
//     const MaterialApp(
//       title: 'Landing page',
//       home: MyWidget(), // Main widget from homepage.dart
//     ),
//   );
// }

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Car audio',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ListeningPage(title: 'Car audio listening page'),
    );
  }
}

// void main() {
//   runApp(
//     const MaterialApp(
//       title: 'Landing page',
//       home: MyWidget(), // Main widget from homepage.dart
//     ),
//   );
// }





// void main() {
//   runApp(
//    MaterialApp(
//       title: 'Landing page',
//       home: MyWidget(), // Main widget from speechText.dart
//     ),
//   );
// }