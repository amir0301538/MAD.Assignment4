import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';

class HistoryScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var p = context.watch<ActivityProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Activity History")),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: p.activities.length,
        itemBuilder: (_, i) {
          var a = p.activities[i];
          return Card(
            elevation: 3,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              title: Text("Lat: ${a.latitude}, Lng: ${a.longitude}"),
              subtitle: Text(a.timestamp),
            ),
          );
        },
      ),
    );
  }
}
