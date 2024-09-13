# Flutter duo app


## Current state 

The drowsiness system detecting whether the driver is tired or not works as explained below:
- The camera detects the face:
 1. If face visible the driver is not tired (not asleep)
 2. If face is not detected, the driver is tired (fell asleep) 

 - The camera detects the eyes open or closed (*REQUIRES CLASSIFICATION MODE FROM MLKIT*):
  1. If the eyes are closed (probability under 0.6) then warning is printed in the console
  2. If eyes are open, all is well


 In the second instance, a warning is sent to the driver

 I researched a lot of packages and used:
 - https://github.com/ricardocaste/face_detection/blob/main/lib/main.dart
 - https://medium.com/@lanresamuel2002/implementing-face-detection-in-flutter-with-google-ml-kit-244d73ecd9af
 - https://pub.dev/packages/google_mlkit_face_detection