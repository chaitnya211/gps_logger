import 'package:background_location_tracker/core/database/database_helper.dart';
import 'package:background_location_tracker/core/services/background_service.dart';
import 'package:background_location_tracker/core/services/permission_service.dart';
import 'package:background_location_tracker/core/utils/app_logger.dart';
import 'package:background_location_tracker/features/home/models/location_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import '../../../core/services/battery_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeController extends GetxController {
  final batteryPercentage = 0.obs;

  final isTracking = false.obs;

  final isLoading = false.obs;

  final ScrollController scrollController = ScrollController();

  final isGettingLocation = false.obs;

  final batteryUpdatedTime = Rx<DateTime?>(null);

  final lastLocationTime = Rx<DateTime?>(null);

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await restoreTrackingState();

    await loadBattery();

    await loadLocations();

    listenForLocationUpdates();
  }

  Future<void> loadBattery() async {
    batteryPercentage.value = await BatteryService.getBatteryPercentage();

    batteryUpdatedTime.value = DateTime.now();
  }

  Future<void> restoreTrackingState() async {
    final prefs = await SharedPreferences.getInstance();

    isTracking.value = prefs.getBool("tracking") ?? false;

    if (isTracking.value) {
      final running = await FlutterBackgroundService().isRunning();

      if (!running) {
        await BackgroundService.startService();
      }
    }
  }

  Future<void> startTracking() async {
    final gpsEnabled = await PermissionService.checkLocationService();

    if (!gpsEnabled) {
      Get.snackbar(
        "Location Disabled",
        "Please enable GPS first.",
      );

      await Geolocator.openLocationSettings();

      return;
    }

    final granted = await PermissionService.requestLocationPermission();

    if (!granted) {
      Get.defaultDialog(
        title: "Permission Required",
        radius: 12,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        middleText:
            "Please allow 'Allow all the time' location permission from Settings to enable background tracking.",
        textCancel: "Cancel",
        textConfirm: "Open Settings",
        onConfirm: () async {
          Get.back();
          await PermissionService.openAppSettingsPage();
        },
      );

      return;
    }

    await BackgroundService.startService();

    isTracking.value = true;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(
      "tracking",
      true,
    );
  }

  Future<void> stopTracking() async {
    await BackgroundService.stopService();
    locations.refresh();

    isTracking.value = false;
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool("tracking", false);
  }

  final FlutterBackgroundService service = FlutterBackgroundService();

  void listenForLocationUpdates() {
    service.on("locationUpdate").listen(
      (event) async {
        if (event == null) return;

        final location = LocationModel(
          latitude: event["latitude"],
          longitude: event["longitude"],
          // accuracy: event["accuracy"],
          accuracy: (event["accuracy"] as num).toDouble(),
          timestamp: DateTime.parse(
            event["timestamp"],
          ),
        );
        isGettingLocation.value = true;
        await DatabaseHelper.instance.insertLocation(
          location,
        );

        AppLogger.info("Location Saved");

        loadLocations();

        loadBattery();

        lastLocationTime.value = location.timestamp;

        isGettingLocation.value = false;

        Future.delayed(
          const Duration(milliseconds: 300),
          () {
            if (scrollController.hasClients) {
              scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
          },
        );
      },
    );
  }

  final locations = <LocationModel>[].obs;
  Future<void> loadLocations() async {
    final data = await DatabaseHelper.instance.getLocations();

    locations.assignAll(data);
  }
}
