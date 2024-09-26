# Flutter duo app

Our focus was to create a music streaming app that can prevent accidents on the road by creating a safe UI and additional features to increase the safety of the driver. We aimed to create a UI that does not rely on buttons but instead focuses on gestures and voice commands as the main navigation mode. This is done to reduce the physical interaction of the driver with the app, especially the one requiring eye contact with the device. We hoped to design unique to the app features whose main aim is to minimize distractions on the road.

## Features

### EYE TRACKER

The drowsiness system detecting whether the driver is tired or not works as explained below:
- The camera detects the face after taking a picture:
 1. If face visible the driver is not tired (not asleep)
 2. If face is not detected, the driver is tired (fell asleep) 

 - The camera detects the eyes open or closed (*REQUIRES CLASSIFICATION MODE FROM MLKIT*):
  1. If the eyes are closed (probability under 0.6) then warning is printed in the console and displayed on the screen
  2. If eyes are open, all is well

### BREAK NOTIFICATION 

For testing purposes, every 10 seconds, a warning is displayed on the screen if you have been driving at 1 km/h (for testing purposes) followed by a sound alert to bring awareness to the driver that they have been driving for too long. It can be closed by clicking the "ok" button. 
Ideally, the app would detect how long the driver has been driving (check engine work/google map route length) and display the warning then.

### SPEED DETECTOR (DANGER MODE)

### VOLUME CHANGE BASED ON ELEVATION (DANGER MODE)

### NIGHT TIME MODE

At night time, sad songs are disabled from playing. Only upbeat songs play and the sad ones are being skipped. It also works with gestures.

### SPEECH TO TEXT

Voice commands are an important feature in our app. Currently on button click the microphone is listening to the voice of the user and stops when button is clicked again.
It also recognizes certain prompts and is able to play/pause/skip/go back to previous song as well as adjust the volume.

## Requirements

#### To Run the App

Android: Version 12 or higher.


##### To Build the App

IDE: An IDE, such as VS Code.

Flutter Extension: Recommended for the IDE of choice.

Android: Android Studio for Android app building.

iOS: Xcode for iOS app building.

## Installation requirements 

#### Prepare the Environment
Ensure you have Flutter installed along with the necessary IDE and platform-specific tools (Android Studio for Android, Xcode for iOS).

#### Run the App
Use the following commands to clean and retrieve dependencies:

```
flutter clean
flutter pub get
flutter run
```

## Dependencies used 

Flutter will get you everything you need! Use *flutter clean first*, to remove all pre-existing dependencies. Then use flutter pub get to get all required dependencies for the app.

  - cupertino_icons: ^1.0.6
  - camera: ^0.11.0+2
  - google_ml_kit: ^0.18.0 
  - permission_handler: ^11.3.1
  - image: ^4.2.0
  - image_picker: ^1.1.2
  - google_ml_face_detection: ^0.0.3
  - audioplayers: ^6.1.0
  - geolocator: ^13.0.1
  - just_audio: ^0.9.40
  - audio_service: ^0.18.15
  - mesh_gradient: ^1.3.7
  - speech_to_text: ^7.0.0


## Resources and references

We used several different packages 
 - https://github.com/ricardocaste/face_detection/blob/main/lib/main.dart
 - https://medium.com/@lanresamuel2002/implementing-face-detection-in-flutter-with-google-ml-kit-244d73ecd9af
 - https://pub.dev/packages/google_mlkit_face_detection
 - https://pub.dev/packages/speech_to_text