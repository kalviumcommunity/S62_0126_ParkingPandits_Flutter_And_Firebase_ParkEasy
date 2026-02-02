import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/parking_service.dart';
import '../models/parking_spot.dart';

class ReportSpotScreen extends StatefulWidget {
  const ReportSpotScreen({super.key});

  @override
  State<ReportSpotScreen> createState() => _ReportSpotScreenState();
}

class _ReportSpotScreenState extends State<ReportSpotScreen> {
  final _nameController = TextEditingController();
  final ParkingService _parkingService = ParkingService();
  LatLng _selectedLocation = const LatLng(12.9716, 77.5946); // Default Bangalore

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Report New Spot")),
      body: Column(
        children: [
          SizedBox(
            height: 300,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: _selectedLocation, zoom: 15),
              onCameraMove: (position) {
                _selectedLocation = position.target;
              },
              markers: {
                Marker(markerId: const MarkerId('new'), position: _selectedLocation),
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const Text("Drag map to position marker on spot"),
                const SizedBox(height: 20),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "Spot Name / Landmark",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (_nameController.text.isEmpty) return;
                    
                    final newSpot = ParkingSpot(
                      id: '', // Firestore will generate ID
                      name: _nameController.text,
                      latitude: _selectedLocation.latitude,
                      longitude: _selectedLocation.longitude,
                      reportedBy: 'user_email', // MVP mock
                      isOccupied: false,
                    );
                    
                    await _parkingService.addSpot(newSpot);
                    if(mounted) Navigator.pop(context);
                  },
                  child: const Text("Submit Spot"),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}