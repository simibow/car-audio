import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:audioplayers/audioplayers.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'homepage.dart';
import 'dart:io';

void main() {
  runApp(
    const MaterialApp(
      title: 'Landing page',
      home: MyWidget(), // Main widget from homepage.dart
    ),
  );
}