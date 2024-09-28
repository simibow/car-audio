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

For testing purposes, every 30 seconds, a warning is displayed on the screen if you have been driving above 5 km/h followed by a sound alert to bring awareness to the driver that they have been driving for too long. It can be closed by clicking the "ok" button.

#### Improvement suggestions

- The app should track driving time continuously, even during short stops at traffic lights or intersections. To avoid false resets, the app should disregard brief pauses in movement and trigger the alert based on the total uninterrupted driving time.
- The app can be integrated with the car's engine data in order to detect when the engine has been running without interruption. This can provide more accurate detection of driving time, even if the GPS signal is weak.

### ALTITUDE DETECTION (DANGER MODE)

The GPS detects the coordinates of the device and sends a request to the [Open Elevation API](https://open-elevation.com/), which sends back the elevation of the point. For testing purposes, if it is above 20 meters the area is considered a high mountainous area with a steep curved roads and the media volume is consequently lowered down to 30%. This is done in order to keep the driver's focus on the road.

#### Improvement suggestions

Instead of relying solely on elevation data, integrate map data to determine the actual road conditions. For instance, the app could use services like Google Maps or OpenStreetMap to identify whether the driver is on a mountainous, narrow, or dangerous road.

### SPEED DETECTION (DRIVE MODE)

Speed is measured by getting GPS data. It is a built-in method from the geolocator package. For testing purposes, the drive mode cap is set to 5km/h. When this limit is exceeded, functionalities such as accessing the home page and settings are blocked, and the user can only play the playlists they already have. This is done in order to limit interaction with the screen, since those pages require the user to look at the screen, type out song names and so on. 

#### Improvement suggestions

Again, short stops, such as at traffic lights or intersections should be ignored and the device should exit drive mode only when a certain timeout has passed. For example, [the average waiting time at traffic lights](https://www.patonsinsurance.co.uk/how-long-to-you-spend-waiting-at-traffic-lights/) is 60-90 seconds, so the device could exit drive mode after this timeout has passsed.

### NIGHT TIME MODE

At night time, sad songs are disabled from playing. Only upbeat songs play and the sad ones are being skipped. It works when the songs play automatically when the previous one finishes, as well as when the user skips or goes back to the previous song.

### SPEECH TO TEXT

Voice commands are an important feature in our app. Currently on button click the microphone is listening to the voice of the user and stops when button is clicked again.
It also recognizes certain prompts and is able to play/pause/skip/go back to previous song as well as adjust the volume.

## Requirements

#### To Run the App

Android: Version 12 or higher.


##### To Build the App

IDE: An IDE, such as VS Code.

Flutter and Dart Extensions: Recommended for the IDE of choice.

Android: Android Studio for Android app building.

iOS: Xcode for iOS app building.

## Installation requirements 

#### Prepare the Environment
Ensure you have Flutter installed along with the necessary IDE and platform-specific tools (Android Studio for Android, Xcode for iOS).

#### Run the App
Use the following commands to clean and retrieve dependencies:

```
cd flutter_application_1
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