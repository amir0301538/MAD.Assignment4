import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/activity.dart';

class ActivityRepository {
  final String baseUrl = "https://your-backend-api.com";

  Future<List<Activity>> fetchActivities() async {
    final res = await http.get(Uri.parse("$baseUrl/activities"));
    final data = jsonDecode(res.body);
    return List<Activity>.from(data.map((a) => Activity.fromJson(a)));
  }

  Future<Activity> createActivity(Activity a, File? image) async {
    var request = http.MultipartRequest("POST", Uri.parse("$baseUrl/activities"));
    request.fields['latitude'] = a.latitude.toString();
    request.fields['longitude'] = a.longitude.toString();
    request.fields['timestamp'] = a.timestamp;

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath('image', image.path));
    }

    var response = await request.send();
    var body = await response.stream.bytesToString();
    return Activity.fromJson(jsonDecode(body));
  }

  Future<void> deleteActivity(String id) async {
    await http.delete(Uri.parse("$baseUrl/activities/$id"));
  }
}
