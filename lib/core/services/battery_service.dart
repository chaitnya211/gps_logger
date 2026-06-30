import 'package:flutter/services.dart';

class BatteryService {
  BatteryService._();

  static const MethodChannel _channel =
      MethodChannel('background_tracker/battery');

  static Future<int> getBatteryPercentage() async {
    try {
      final battery =
          await _channel.invokeMethod<int>('getBatteryPercentage');

      return battery ?? 0;
    } on PlatformException {
      return 0;
    }
  }
}