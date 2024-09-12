import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';

void main() {
  runApp(
    MaterialApp(
      title: 'Landing page',
      home: MyWidget(),
    ),
  );
}

// This is the main page to log in make an account etc. That's what you see after you decide to sign up.

class MyWidget extends StatelessWidget {
  const MyWidget({super.key});
  static const Color main1 =  Color(0x2A030E);
  static const Color main2 =  Color(0x3A105C);

  @override
  Widget build(BuildContext context) {
    return SafeArea (
    child: MaterialApp(
      theme: ThemeData(
        fontFamily: 'Inter',
        // scaffoldBackgroundColor: red, // Set the background color
      ),
            home: Scaffold(
              backgroundColor: Colors.transparent,
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    main1,
                    main2,
                  ],
                ),
              ),
              child: Center(
             
                  ),

            )
            )
            )
            );
            }
            }
