import 'package:background_location_tracker/core/utils/date_formatter.dart';
import 'package:background_location_tracker/features/home/widgets/control_buttons.dart';
import 'package:background_location_tracker/features/home/widgets/location_tile.dart';
import 'package:background_location_tracker/features/home/widgets/status_card.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/home_controller.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final HomeController controller = Get.put(HomeController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: const Text("Background Tracker"),
        ),
        body: Obx(
          () => Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                StatusCard(
                  title: "Battery",
                  value: "${controller.batteryPercentage.value} %",
                  icon: Icons.battery_full,
                  color: Colors.green,
                ),
                const SizedBox(height: 10),
                StatusCard(
                  title: "Tracking Status",
                  value:
                      controller.isTracking.value ? "🟢 Active" : "🔴 Stopped",
                  icon: Icons.gps_fixed,
                  color:
                      controller.isTracking.value ? Colors.green : Colors.red,
                ),
                const SizedBox(height: 10),
                StatusCard(
                  title: "Last Battery Update",
                  value: controller.batteryUpdatedTime.value == null
                      ? "-"
                      : DateFormatter.format(
                          controller.batteryUpdatedTime.value!,
                        ),
                  icon: Icons.access_time,
                  color: Colors.blue,
                ),
                const SizedBox(height: 10),
                StatusCard(
                  title: "Last Location",
                  value: controller.lastLocationTime.value == null
                      ? "-"
                      : DateFormatter.format(
                          controller.lastLocationTime.value!,
                        ),
                  icon: Icons.location_on,
                  color: Colors.orange,
                ),
                const SizedBox(height: 15),
                if (controller.isGettingLocation.value)
                  const Row(
                    children: [
                      SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text("Fetching current location...")
                    ],
                  ),
                const SizedBox(height: 15),
                ControlButtons(
                  isTracking: controller.isTracking.value,
                  onStart: controller.startTracking,
                  onStop: controller.stopTracking,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: controller.locations.isEmpty
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.location_off,
                              size: 70,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "No locations recorded yet",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              "Press START to begin tracking.",
                            )
                          ],
                        )
                      : ListView.builder(
                          controller: controller.scrollController,
                          reverse: true,
                          itemCount: controller.locations.length,
                          itemBuilder: (_, index) => LocationTile(
                            location: controller.locations[index],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ));
  }
}
