package com.example.background_location_tracker

import android.content.Context
import android.os.BatteryManager

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "background_tracker/battery"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL
        ).setMethodCallHandler { call, result ->

            if (call.method == "getBatteryPercentage") {

                val batteryManager =
                    getSystemService(Context.BATTERY_SERVICE)
                            as BatteryManager

                val battery =
                    batteryManager.getIntProperty(
                        BatteryManager.BATTERY_PROPERTY_CAPACITY
                    )

                result.success(battery)

            } else {

                result.notImplemented()

            }
        }
    }
}