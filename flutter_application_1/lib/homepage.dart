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
}// test

// This is the homepage of the app
class MyWidget extends StatelessWidget {
  const MyWidget({super.key});
static const Color main1 = Color(0xFF2A030E); // Dark black
static const Color main2 = Color(0xFF3A105C); // Dark blue
static const Color main3 = Color(0x8D86C9);   // Semi-transparent lavender

@override
Widget build(BuildContext context) {
  return SafeArea(
    child: MaterialApp(
      debugShowCheckedModeBanner: false, // Hide the debug tag
      theme: ThemeData(
        fontFamily: 'Inter',
      ),
      home: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent, 
          centerTitle: true, // Center the title
          title: const Text(
            'THE APP', 
            style: TextStyle(
              color: Colors.white,
              fontSize: 25, 
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () {
                Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SettingsPage()),);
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
                stops: [ // Trying to manipulate the gradient
                  0.0,
                  
                  1.0
                ]
              ),
            ),
            
            child: Padding(
              padding: const EdgeInsets.only(left: 25.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                const SizedBox(height: 10), 

                  const Text(
                    'Recently played',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8), 
                  Container(
                    height: 120, 
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, 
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
                  const SizedBox(height: 8), 
                  Container(
                    height: 120, 
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, 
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
                  const SizedBox(height: 10), 
                  Container(
                    height: 120, 
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, 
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
                  const SizedBox(height: 8), 
                  Container(
                    height: 120, 
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center, 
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
// This is the bottom navbar that is visible all the time, can be coded to be functional on press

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

// This will be the second settings page, where danger mode and other functionalities can be edited
class SettingsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      title: const Text(
            'Settings', 
            style: TextStyle(
              color: Colors.white,
              fontSize: 25, 
              fontWeight: FontWeight.bold,
            ),
          ),        
        centerTitle: true, // Center the title
        backgroundColor: Colors.black, 
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white,),
          onPressed: () {
            Navigator.of(context).pop(); // Navigate back to the previous page
          },
        ),
      ),
      body: Center(
        child: Text(
          'Settings Page',
          style: TextStyle(
            fontSize: 24,
            color: Colors.black),
        ),
      ),
    );
  }
}
