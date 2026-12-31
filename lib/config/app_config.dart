class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://groundtruthai-1-ydoo.onrender.com/api/v1',
  );

  static const String mapTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String mapUserAgentPackageName =
      'com.groundtruth.groundtruth_citizen_app';

  static const String defaultCityId = 'hyd-in';
  static const String defaultCityName = 'Hyderabad';
  static const double defaultLat = 17.3850;
  static const double defaultLng = 78.4867;
  static const double defaultZoom = 12.5;

  static const List<CityOption> cities = [
    CityOption(id: 'hyd-in', name: 'Hyderabad', lat: 17.3850, lng: 78.4867),
    CityOption(id: 'blr-in', name: 'Bengaluru', lat: 12.9716, lng: 77.5946),
    CityOption(id: 'che-in', name: 'Chennai', lat: 13.0827, lng: 80.2707),
    CityOption(id: 'mum-in', name: 'Mumbai', lat: 19.0760, lng: 72.8777),
    CityOption(id: 'del-in', name: 'Delhi', lat: 28.6139, lng: 77.2090),
    CityOption(id: 'pun-in', name: 'Pune', lat: 18.5204, lng: 73.8567),
  ];

  static const Duration requestTimeout = Duration(seconds: 45);
}

class CityOption {
  final String id;
  final String name;
  final double lat;
  final double lng;

  const CityOption({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
  });
}
