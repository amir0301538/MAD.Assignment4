import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/activity.dart';

class ActivityProvider extends ChangeNotifier {
  List<Activity> activities = [];
  final box = Hive.box("activities");

  ActivityProvider() {
    loadActivities();
  }

  void addActivity(Activity a) {
    activities.insert(0, a);
    saveToHive();
    notifyListeners();
  }

  void loadActivities() {
    var raw = box.get("list", defaultValue: []);
    activities = List<Map>.from(raw)
        .map((x) => Activity.fromJson(Map<String, dynamic>.from(x)))
        .toList();
    notifyListeners();
  }

  void saveToHive() {
    box.put("list", activities.map((a) => a.toJson()).toList());
  }
}
