import 'package:disable_battery_optimization/disable_battery_optimization.dart';

class BatteryOptimizationService {
  static Future<void> request() async {
    final isDisabled =
        await DisableBatteryOptimization.isBatteryOptimizationDisabled;

    if (!isDisabled!) {
      await DisableBatteryOptimization.showDisableBatteryOptimizationSettings();
    }
  }
}