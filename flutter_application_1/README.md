# Flutter duo app


## Features

### EYE TRACKER

The drowsiness system detecting whether the driver is tired or not works as explained below:
- The camera detects the face after taking a picture:
 1. If face visible the driver is not tired (not asleep)
 2. If face is not detected, the driver is tired (fell asleep) 

 - The camera detects the eyes open or closed (*REQUIRES CLASSIFICATION MODE FROM MLKIT*):
  1. If the eyes are closed (probability under 0.6) then warning is printed in the console
  2. If eyes are open, all is well

 I researched a lot of packages and used:
 - https://github.com/ricardocaste/face_detection/blob/main/lib/main.dart
 - https://medium.com/@lanresamuel2002/implementing-face-detection-in-flutter-with-google-ml-kit-244d73ecd9af
 - https://pub.dev/packages/google_mlkit_face_detection

### BREAK NOTIFICATION 

For testing purposes, every 4 seconds, a warning is displayed on the screen, followed by a sound alert to bring awareness to the driver that they have been driving for too long. It can be closed by clicking the "ok" button. 
Ideally, the app would detect how long the driver has been driving (check engine work/google map route length) and display the warning then.

### SPEED DETECTOR (DANGER MODE)

### VOLUME CHANGE BASED ON ELEVATION (DANGER MODE)

### SPEECH TO TEXT

Voice commands are an important feature in our app. Currently on button click the microphone is listening to the voice of the user and stops when button is clicked again.
It also recognizes certain prompts and is able to execute a function afterward.

## Requirements

#### To Run the App

Android: Version 12 or higher.


##### To Build the App

IDE: An IDE, such as VS Code.

Flutter Extension: Recommended for the IDE of choice.

Android: Android Studio for Android app building.

iOS: Xcode for iOS app building.

## Dependencies used 

Flutter will get you everything you need! Use *flutter clean first*, to remove all pre-existing dependencies. Then use flutter pub get to get all required dependencies for the app.
