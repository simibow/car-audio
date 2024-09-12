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
  return SafeArea(
    child: MaterialApp(
      debugShowCheckedModeBanner: false, // Hide the debug tag
      theme: ThemeData(
        fontFamily: 'Inter',
        // scaffoldBackgroundColor: red, // Set the background color
      ),
      home: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.grey.shade900, // Background color for the AppBar
          elevation: 1, // Shadow for a more seamless look
          centerTitle: true, // Center the title
          title: Text(
            'THE APP', // Replace with your desired title
            style: TextStyle(
              color: Colors.white,
              fontSize: 25, // Adjust font size as needed
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.settings, color: Colors.white),
              onPressed: () {
                // Handle settings icon press
              },
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                main1,
                main2,
              ],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(30.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recently played',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 20), // Add spacing between text and row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center, // Center align images horizontally
                  children: [
                    Image.asset('assets/album1.jpeg', width: 100, height: 100), // Adjust size as needed
                    SizedBox(width: 10), // Add spacing between images
                    Image.asset('assets/album2.jpeg', width: 100, height: 100), // Example additional image
                    // Add more images if needed
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
}