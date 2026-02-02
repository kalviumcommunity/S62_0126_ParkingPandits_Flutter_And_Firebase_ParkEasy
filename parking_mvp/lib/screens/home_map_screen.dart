import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/parking_service.dart';
import '../models/parking_spot.dart';
import 'report_spot_screen.dart';
import 'profile_screen.dart';

class HomeMapScreen extends StatefulWidget {
  const HomeMapScreen({super.key});

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  final ParkingService _parkingService = ParkingService();
  
  // Default Location: MG Road, Bangalore
  static const CameraPosition _kBangalore = CameraPosition(
    target: LatLng(12.9716, 77.5946),
    zoom: 14.4746,
  );

  Set<Marker> _markers = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Find Parking"),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          )
        ],
      ),
      body: StreamBuilder<List<ParkingSpot>>(
        stream: _parkingService.getParkingSpots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Error loading spots"));
          
          // Rebuild markers when data changes
          if (snapshot.hasData) {
            _markers = snapshot.data!.map((spot) {
              return Marker(
                markerId: MarkerId(spot.id),
                position: LatLng(spot.latitude, spot.longitude),
                icon: spot.isOccupied 
                    ? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed) 
                    : BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                infoWindow: InfoWindow(
                  title: spot.name,
                  snippet: spot.isOccupied ? "Occupied" : "Available - Tap to Reserve",
                  onTap: () {
                    if (!spot.isOccupied) {
                      _showReserveDialog(spot);
                    }
                  }
                ),
              );
            }).toSet();
          }

          return GoogleMap(
            mapType: MapType.normal,
            initialCameraPosition: _kBangalore,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportSpotScreen()));
        },
        label: const Text("Report Spot"),
        icon: const Icon(Icons.add_location),
      ),
    );
  }

  void _showReserveDialog(ParkingSpot spot) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Reserve ${spot.name}?"),
        content: const Text("Reserving this spot will mark it as occupied."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              // Using a mock User ID for MVP simplicity. In real app use AuthService().currentUser.uid
              await _parkingService.reserveSpot(spot.id, "current_user_id"); 
              if(mounted) Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Spot Reserved!")));
            },
            child: const Text("Reserve Now"),
          )
        ],
      ),
    );
  }
}