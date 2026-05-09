/// The Type for all map coordinates in the application.
class MapCoordinate {
  MapCoordinate({
    required this.latitude,
    required this.longitude,
    this.elevation,
  });

  final double latitude;
  final double longitude;
  final double? elevation;
}

extension MapCoordinateUtils on MapCoordinate {
  /// returns whatever the elevation field not null
  bool get hasElevation => elevation != null;

  /// return a record of (latitude, longitude)
  (double, double) get vector2D => (latitude, longitude);

  /// return a record of (latitude, longitude, elevation)
  (double, double, double?) get vector3D => (latitude, longitude, elevation);
}