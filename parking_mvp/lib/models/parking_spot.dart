class ParkingSpot {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final String reportedBy;
  final bool isOccupied;
  final String? reservedBy;

  ParkingSpot({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.reportedBy,
    this.isOccupied = false,
    this.reservedBy,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'reportedBy': reportedBy,
      'isOccupied': isOccupied,
      'reservedBy': reservedBy,
    };
  }

  // Create from Firestore Document
  factory ParkingSpot.fromMap(String id, Map<String, dynamic> map) {
    return ParkingSpot(
      id: id,
      name: map['name'] ?? 'Unknown Spot',
      latitude: map['latitude'] ?? 0.0,
      longitude: map['longitude'] ?? 0.0,
      reportedBy: map['reportedBy'] ?? '',
      isOccupied: map['isOccupied'] ?? false,
      reservedBy: map['reservedBy'],
    );
  }
}