import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:speech_to_text/speech_to_text.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'circle.dart';
import 'dart:io';

void main() {
  runApp(
   MaterialApp(
      title: 'Landing page',
      home: BeatingCircle(), // Main widget from speechText.dart
    ),
  );
}