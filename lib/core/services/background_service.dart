import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:intl/intl.dart';

import '../utils/app_logger.dart';

class BackgroundService {
  static final FlutterBackgroundService _service = FlutterBackgroundService();

  static Future<void> initializeService() async {
    await _service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: onStart,
        autoStart: false,
        isForegroundMode: true,
        autoStartOnBoot: false,
        foregroundServiceNotificationId: 100,
        initialNotificationTitle: "Background Tracker",
        initialNotificationContent: "Service Initializing...",
      ),
      iosConfiguration: IosConfiguration(),
    );
  }

  static Future<void> startService() async {
    await _service.startService();
  }

  static Future<void> stopService() async {
    _service.invoke("stopService");
  }
}

Future<void> fetchLocation(ServiceInstance service) async {
  AppLogger.info("Fetching Location...");

  try {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
      timeLimit: const Duration(seconds: 20),
    );

    AppLogger.info(
      "Location : ${position.latitude}, ${position.longitude}",
    );

    service.invoke(
      "locationUpdate",
      {
        "latitude": position.latitude,
        "longitude": position.longitude,
        "accuracy": position.accuracy,
        "timestamp": DateTime.now().toIso8601String(),
      },
    );

    if (service is AndroidServiceInstance) {
      service.setForegroundNotificationInfo(
        title: "Background Tracker",
        content:
            "Last Updated : ${DateFormat('hh:mm a').format(DateTime.now())}",
      );
    }
  } catch (e) {
    AppLogger.error(e.toString());
  }
}

@pragma('vm:entry-point')
void onStart(ServiceInstance service) {
  AppLogger.info("Background Service Started");

  if (service is AndroidServiceInstance) {
    service.setForegroundNotificationInfo(
      title: "Background Tracker",
      content: "Tracking started",
    );
  }

  service.on("stopService").listen((event) {
    AppLogger.info("Stopping Service");

    service.stopSelf();
  });

  fetchLocation(service);

  Timer.periodic(
    const Duration(seconds: 60),
    (_) => fetchLocation(service),
  );
}
