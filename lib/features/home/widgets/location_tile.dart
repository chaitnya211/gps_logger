import 'package:background_location_tracker/features/home/models/location_model.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/date_formatter.dart';

class LocationTile extends StatelessWidget {
  final LocationModel location;

  const LocationTile({
    super.key,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on),

        title: Text(
          "${location.latitude}, ${location.longitude}",
        ),

        subtitle: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [

            Text(
              "Accuracy : ${location.accuracy.toStringAsFixed(2)} m",
            ),

            Text(
              DateFormatter.format(
                location.timestamp,
              ),
            ),

          ],
        ),
      ),
    );
  }
}