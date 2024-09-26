import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
//import 'package:google_ml_kit/google_ml_kit.dart';
//import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:audioplayers/audioplayers.dart';
// import 'package:permission_handler/permission_handler.dart';
import 'dart:async';
import 'dart:io';
import 'main.dart';
import 'drowsiness_system.dart';
import 'speechText.dart';

// void main() {
//   runApp(
//     const MaterialApp(
//       title: 'Landing page',
//       home: HomePageReal(),
//     ),
//   );
// }// test

class HomePageReal extends StatefulWidget {
  const HomePageReal({super.key});
  
  static const Color main1 = Color(0xFF2A030E); // Dark black
  static const Color main2 = Color(0xFF3A105C); // Dark blue
  static const Color main3 = Color(0x8D86C9);   
  @override
  State<HomePageReal> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<HomePageReal> {
  int _selectedIndex = 0;

  Future<void> _onItemTapped(int index) async { // Bottom navigation open
    setState(() {
      _selectedIndex = index;
    });

    if (index == 2) { // Camera icon tapped
      // Get available cameras
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      // Navigate to TakePictureScreen with the front camera
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TakePictureScreen(camera: frontCamera)));
      }
    
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VoiceCommandSystem() )); // Navigate to the speech to text area
    }
  }

   // Semi-transparent lavender
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          centerTitle: true,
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
                  MaterialPageRoute(builder: (context) => SettingsPage()), // Navigate to the settings page
                );
              },
            ),
          ],
        ),
        body: Stack(
          children:[ SingleChildScrollView(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [HomePageReal.main1, HomePageReal.main2],
                  stops: [0.0, 1.0],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 15.0),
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
                          Image.asset('assets/album8.webp', width: 100, height: 100),
                          const SizedBox(width: 10),
                          Image.asset('assets/album9.jpeg', width: 100, height: 100),
              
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
                            Image.asset('assets/album6.png', width: 100, height: 100),
                            const SizedBox(width: 10),
                            Image.asset('assets/album2.png', width: 100, height: 100),
                            const SizedBox(width: 10),
                            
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
                            Image.asset('assets/album5.webp', width: 100, height: 100),
                            const SizedBox(width: 10),
                            Image.asset('assets/album6.png', width: 100, height: 100),
                            const SizedBox(width: 10),
                          
                          ],
                        ),
                      ),
                    ),
                    // ElevatedButton(
                    //   onPressed: () async {
                    //     // Get available cameras
                    //     final cameras = await availableCameras();
                    //     final frontCamera = cameras.firstWhere(
                    //       (camera) => camera.lensDirection == CameraLensDirection.front,
                    //       orElse: () => cameras.first,
                    //     );

                    //     // Navigate to TakePictureScreen with the front camera
                    //     Navigator.push(
                    //       context,
                    //       MaterialPageRoute(
                    //         builder: (context) => TakePictureScreen(camera: frontCamera),
                    //       ),
                    //     );
                    //   },
                    //   child: Text('Open Camera'),
                    // ),         
                    Center(
                      child: WarningScreen(), // If necessary then open the warning screen
                    ),
                  ],
                ),
              ),
            ),
          ),
          ]),
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: Colors.white,
          unselectedItemColor: Colors.white.withOpacity(0.6),
          iconSize: 30,
          currentIndex: _selectedIndex,
          onTap: _onItemTapped, // Handle taps here
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt),
              label: '',
              
            ),
          ],
        ),
      ),
    );
  }
}
// Creating the warning screen that pops up (function)
class WarningScreen extends StatefulWidget {
  @override
  _WarningScreenState createState() => _WarningScreenState();
}
class _WarningScreenState extends State<WarningScreen> {
  bool _showWarning = false; // At first don't display the warning container
  Timer? _timer;
  late AudioPlayer _audioPlayer; // Initialize the sound

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _startTimer();
  }

// Display warning every 4 seconds for testing purposes
  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 4), (timer) {
      if (!_showWarning) { // If the warning is showing, don't keep printing new warning in the console (pause timer)
        setState(() {
          _showWarning = true;
          _playAlertSound();
        });
      }
    });
  }

// Play the alert sound
  Future<void> _playAlertSound() async {
    await _audioPlayer.play(AssetSource('alert.mp3'));
  }

// Function to turn off the warning when the "OK" button is pressed
  void _dismissWarning() {
    setState(() {
      _showWarning = false;
    });
    _startTimer();
  }

// After displaying the warning close it
  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

// UI of the warning
@override
  Widget build(BuildContext context) {
    return _showWarning
        ? Stack(
            children: [
              // Black overlay
              Container( // Doesnt work
                color: Colors.black.withOpacity(0.6),
              ),
              // Warning content
              Center(
                child: Container(
                  margin: EdgeInsets.all(24),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.purple.shade800,
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Warning: TAKE A BREAK. You have been driving for more than 6 hours.',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: _dismissWarning,
                        child: Text('OK'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )
        : SizedBox.shrink(); // Display nothing if no warning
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
        centerTitle: true,
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop(); // Navigate back to the previous page
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [HomePageReal.main1, HomePageReal.main2],
            stops: [0.0, 1.0],
          ),
        ),
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // GESTURES section
            Text(
              'GESTURES',
              style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: null,
              style: ElevatedButton.styleFrom(
                backgroundColor: HomePageReal.main2, // Set the background color to purple
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Edit Gestures',  style: TextStyle(color: Colors.white)),
                  Icon(Icons.arrow_forward_ios_rounded, color:Colors.white),
                ],
              ),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const WalkthroughPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: HomePageReal.main2, // Set the background color to purple
              ),
   
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Gestures Walkthrough', style: TextStyle(color: Colors.white,)),
                  Icon(Icons.arrow_forward_ios_rounded, color:Colors.white),
                ],
              ),
            ),
            SizedBox(height: 32), // Space between sections

            // SOUND CONTROL section
            Text(
              'SOUND CONTROL',
              style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: null,
              style: ElevatedButton.styleFrom(
                backgroundColor: HomePageReal.main2, // Set the background color to purple
              ),
        
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Danger mode',  style: TextStyle(color: Colors.white)),
                  Icon(Icons.arrow_forward_ios_rounded, color:Colors.white),
                ],
              ),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: null,
              style: ElevatedButton.styleFrom(
                backgroundColor: HomePageReal.main2, // Set the background color to purple
              ),
           
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Night mode',  style: TextStyle(color: Colors.white)),
                  Icon(Icons.arrow_forward_ios_rounded, color:Colors.white),
                ],
              ),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: null,
             style: ElevatedButton.styleFrom(
                backgroundColor: HomePageReal.main2, // Set the background color to purple
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Phone calls',  style: TextStyle(color: Colors.white)),
                  Icon(Icons.arrow_forward_ios_rounded, color:Colors.white),
                ],
              ),
            ),
            SizedBox(height: 32),

            // CONNECTION section
            Text(
              'CONNECTION',
              style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed:null,
             style: ElevatedButton.styleFrom(
                backgroundColor: HomePageReal.main2, // Set the background color to purple
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Bluetooth connection',  style: TextStyle(color: Colors.white)),
                  Icon(Icons.arrow_forward_ios_rounded, color:Colors.white),
                ],
              ),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: null,
              style: ElevatedButton.styleFrom(
                backgroundColor: HomePageReal.main2, // Set the background color to purple
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('USB connection',  style: TextStyle(color: Colors.white)),
                  Icon(Icons.arrow_forward_ios_rounded, color:Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Start of the walkthrough
class WalkthroughPage extends StatelessWidget {
  const WalkthroughPage({super.key});

@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestures Walkthrough',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop(); // Navigate back to the previous page
          },
        ),
      ),
      body: Align(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [HomePageReal.main1, HomePageReal.main2],
              stops: [0.0, 1.0],
            ),
          ),
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

                            SizedBox(height: 40,),

        
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(child: Icon(Icons.help_center, color: Colors.white, size: 150,)),
              ),
        
              SizedBox(height: 10,),
        
              Padding(
                padding: const EdgeInsets.all(15.0),
                child: Center(
                  child: Text('FIND OUT HOW TO SKIP, PLAY AND REPEAT YOUR FAVORITE SONGS', 
                  textAlign: TextAlign.center,
                  
                  style: 
                  TextStyle(
                    color: Colors.white, fontSize: 20
                    , fontWeight: FontWeight.bold,
                    ),),
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Text('To make your driving experience even safer, we created a gesture based solution.',
                  textAlign: TextAlign.center, 
                  style: 
                  TextStyle(
                    color: Colors.white, fontSize: 16, 
                    ),),
                ),
              ),
        
              SizedBox(height: 50,),
        
              Center(
                child: ElevatedButton(onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const WalkthroughDisplayed()),
                  );
                }, style:ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF8D86C9)), 
                child: 
                Text('Start walkthrough', style: TextStyle(color: Colors.white),)), //Open the actual walkthrough
              )
            ],
          ),
        ),
      ),
    );
  }
}

class WalkthroughDisplayed extends StatelessWidget {
  const WalkthroughDisplayed({super.key});

@override
  Widget build(BuildContext context) {
    return Scaffold(
                resizeToAvoidBottomInset : false,

      appBar: AppBar(
        title: const Text(
          'Gestures Walkthrough',
          style: TextStyle(
            color: Colors.white,
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop(); // Navigate back to the previous page
          },
        ),
      ),
      body: SingleChildScrollView(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [HomePageReal.main1, HomePageReal.main2],
              stops: [0.0, 1.0],
            ),
          ),
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Center(
                child: Text('PLAY/PAUSE SONG',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 27, fontWeight:FontWeight.bold,
                  ),),
              ),
              
              SizedBox(height:20),
        
              Text('To play or pause the song, double tap the screen',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 16, 
                  ),),
              Center(child: Icon(Icons.touch_app, color: Colors.purple.shade300, size:70,)),
        
              SizedBox(height:20),
        
              Center(
                child: Text('PLAY NEXT SONG',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 27, fontWeight:FontWeight.bold,
                  ),),
              ),
        
              SizedBox(height:20),
        
              Text('To play the next song (skip current), simply swipe left',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 16, 
                  ),),
              
              Center(child: Icon(Icons.arrow_back, color: Colors.purple.shade300,size:70)),
        
              SizedBox(height:20),
        
              Center(
                child: Text('PLAY PREVIOUS SONG',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 27, fontWeight:FontWeight.bold,
                  ),),
              ),
        
              SizedBox(height:20),
        
              Text('To play the previous song, simply swipe right',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 16, 
                  ),),
        
                Center(child: Icon(Icons.arrow_forward, color: Colors.purple.shade300,size:70)),
        
              SizedBox(height:20),
        
              Center(
                child: Text('OPEN HOMEPAGE',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 27, fontWeight:FontWeight.bold,
                  ),),
              ),
        
              SizedBox(height:20),
        
              Text('To go back to homepage, swipe down (NOT AVAILABLE IN DANGER MODE)',
                textAlign: TextAlign.justify, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 16, 
                  ),),
        
              Center(child: Icon(Icons.arrow_upward, color: Colors.purple.shade300,size:70)),
              Divider(height: 20,),

              SizedBox(height:60),

              Text('You are now ready to play your favorite sounds..',
                textAlign: TextAlign.center, 
                style: 
                TextStyle(
                  color: Colors.white, fontSize: 20,fontWeight: FontWeight.bold
                ),),

             SizedBox(height:60),

              Center(child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HomePageReal()),
                  );}, 
                style:ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF8D86C9)), 
                  child: Text('Open Homepage', 
                  style: TextStyle( color: Colors.white,))))

            ],
          ),
        ),
      ),
    );
  }
}
