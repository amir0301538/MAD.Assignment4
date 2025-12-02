import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import '../models/activity.dart';
import 'history_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng? currentLatLng;
  File? imageFile;
  Uint8List? webImage;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  Future<void> getLocation() async {
    await Geolocator.requestPermission();
    var pos = await Geolocator.getCurrentPosition();
    setState(() {
      currentLatLng = LatLng(pos.latitude, pos.longitude);
    });
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);

    if (picked != null) {
      if (kIsWeb) {
        webImage = await picked.readAsBytes();
      } else {
        imageFile = File(picked.path);
      }
      setState(() {});
    }
  }

  void saveActivity() {
    if (currentLatLng == null) return;
    var activity = Activity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      latitude: currentLatLng!.latitude,
      longitude: currentLatLng!.longitude,
      timestamp: DateTime.now().toIso8601String(),
      imageBytes: webImage,
      imageFile: imageFile,
    );

    context.read<ActivityProvider>().addActivity(activity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Activity Logged!"), backgroundColor: Colors.teal),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentLatLng == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Smart Tracker Web"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, "/history"),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Card(
              elevation: 4,
              margin: const EdgeInsets.all(12),
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: currentLatLng!,
                  initialZoom: 15,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                    "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: currentLatLng!,
                        child: const Icon(Icons.location_pin,
                            color: Colors.red, size: 40),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Image preview
          if (webImage != null || imageFile != null)
            Container(
              height: 150,
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                image: DecorationImage(
                  fit: BoxFit.cover,
                  image: kIsWeb
                      ? MemoryImage(webImage!)
                      : FileImage(imageFile!) as ImageProvider,
                ),
              ),
            ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              FilledButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text("Capture"),
              ),
              FilledButton.icon(
                onPressed: saveActivity,
                icon: const Icon(Icons.add_location_alt),
                label: const Text("Log Activity"),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
