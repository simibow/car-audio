import 'package:flutter/services.dart';

class VolumeUtils {
  static const MethodChannel _channel = MethodChannel('com.example.volume');

  static Future<int?> getMediaVolume() async {
    final int? volume = await _channel.invokeMethod('getMediaVolume');
    return volume;
  }
}