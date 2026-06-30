import 'package:flutter/material.dart';

class ControlButtons extends StatelessWidget {
  final bool isTracking;

  final VoidCallback onStart;

  final VoidCallback onStop;

  const ControlButtons({
    super.key,
    required this.isTracking,
    required this.onStart,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [

        Expanded(
          child: ElevatedButton(
            onPressed:
                isTracking ? null : onStart,
            child: const Text("START"),
          ),
        ),

        const SizedBox(width: 15),

        Expanded(
          child: ElevatedButton(
            onPressed:
                isTracking ? onStop : null,
            child: const Text("STOP"),
          ),
        ),

      ],
    );
  }
}