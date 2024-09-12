import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';

void main() {
  runApp(
    const MaterialApp(
      title: 'Landing page',
      home: MyWidget(),
    ),
  );
}

// This is the main page to log in make an account etc. That's what you see after you decide to sign up.
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});
  static const Color main1 =  Color(0x002a030e);
  static const Color main2 =  Color(0x003a105c);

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
          title: const Text(
            'THE APP', // Replace with your desired title
            style: TextStyle(
              color: Colors.white,
              fontSize: 25, // Adjust font size as needed
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () {
                // Handle settings icon press
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Container(
            decoration: const BoxDecoration(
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
              padding: const EdgeInsets.only(left: 25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Recently played',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10), // Add spacing between text and row
                  Container(
                    height: 120, // Adjust height if needed
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, // Center align images horizontally
                        children: [
                          Image.asset('assets/album1.jpeg', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album2.png', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album3.webp', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album4.webp', width: 100, height: 100),
                        ],
                      ),
                    ),
                  ),
          
                  const Text(
                    'Your podcasts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10), // Add spacing between text and row
                  Container(
                    height: 120, // Adjust height if needed
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, // Center align images horizontally
                        children: [
                          Image.asset('assets/album10.png', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album9.jpeg', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album8.webp', width: 100, height: 100),
                        ],
                      ),
                    ),
                  ),
          
                  const Text(
                    'We think you might like these',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10), // Add spacing between text and row
                  Container(
                    height: 120, // Adjust height if needed
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, // Center align images horizontally
                        children: [
                          Image.asset('assets/album5.webp', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album6.png', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album7.jpeg', width: 100, height: 100),
                        ],
                      ),
                    ),
                  ),
          
                  const Text(
                    'New releases',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10), // Add spacing between text and row
                  Container(
                    height: 120, // Adjust height if needed
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, // Center align images horizontally
                        children: [
                          Image.asset('assets/album7.jpeg', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album5.webp', width: 100, height: 100),
                          
                        ],
                      ),
                    ),
                  )
                ]
              ),
              
            ),
          ),
          
        ),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.transparent, // Transparent background
          elevation: 0, 
          selectedItemColor: Colors.white, //Full opacity if selected
          unselectedItemColor: Colors.white.withOpacity(0.6), // Color of unselected icons
          iconSize: 30, // Increase icon size
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: '', // Empty label
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: '', // Empty label
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.library_music_rounded),
              label: '', // Empty label
              )
            ]
          )
        )
      ),
    );
  }
}