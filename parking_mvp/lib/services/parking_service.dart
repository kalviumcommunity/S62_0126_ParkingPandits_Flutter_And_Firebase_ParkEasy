import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/parking_spot.dart';

class ParkingService {
  final CollectionReference _spots = FirebaseFirestore.instance.collection('parking_spots');

  // Stream of all parking spots
  Stream<List<ParkingSpot>> getParkingSpots() {
    return _spots.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return ParkingSpot.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // Add a new spot (Report)
  Future<void> addSpot(ParkingSpot spot) async {
    await _spots.add(spot.toMap());
  }

  // Reserve a spot
  Future<void> reserveSpot(String spotId, String userId) async {
    await _spots.doc(spotId).update({
      'isOccupied': true,
      'reservedBy': userId,
    });
  }

  // Release a spot
  Future<void> releaseSpot(String spotId) async {
    await _spots.doc(spotId).update({
      'isOccupied': false,
      'reservedBy': null,
    });
  }
}