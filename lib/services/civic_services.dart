import '../models/models.dart';
import 'api_client.dart';

class IncidentService {
  final ApiClient _api;

  IncidentService({ApiClient? api}) : _api = api ?? ApiClient();

  Future<List<IncidentSummary>> fetchIncidents({
    String? cityId,
    String? category,
    String? status,
    int page = 0,
    int size = 25,
  }) async {
    final query = <String, String>{
      'page': page.toString(),
      'size': size.toString(),
    };
    if (cityId != null && cityId.isNotEmpty) query['cityId'] = cityId;
    if (category != null && category.isNotEmpty) query['category'] = category;
    if (status != null && status.isNotEmpty) query['status'] = status;

    final data = await _api.get('/incidents', query: query);
    return _parseIncidentList(data);
  }

  Future<List<IncidentSummary>> fetchNearbyIncidents({
    required double lat,
    required double lng,
    double radiusMeters = 5000,
    String? cityId,
    String? category,
  }) async {
    final query = <String, String>{
      'lat': lat.toString(),
      'lng': lng.toString(),
      'radiusMeters': radiusMeters.toStringAsFixed(0),
    };
    if (cityId != null && cityId.isNotEmpty) query['cityId'] = cityId;
    if (category != null && category.isNotEmpty) query['category'] = category;

    final data = await _api.get('/incidents/nearby', query: query);
    return _parseIncidentList(data);
  }

  Future<List<IncidentSummary>> fetchMapIncidents({String? cityId}) async {
    final query = <String, String>{};
    if (cityId != null && cityId.isNotEmpty) query['cityId'] = cityId;
    final data = await _api.get('/incidents/map', query: query);
    return _parseIncidentList(data);
  }

  Future<Map<String, dynamic>> fetchIncidentDetails(String id) async {
    final data = await _api.get('/incidents/$id');
    return Map<String, dynamic>.from(data as Map);
  }

  List<IncidentSummary> _parseIncidentList(dynamic data) {
    List<dynamic> items = const [];
    if (data is List) {
      items = data;
    } else if (data is Map && data['content'] is List) {
      items = data['content'] as List;
    }
    return items
        .whereType<Map>()
        .map((e) => IncidentSummary.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}

class ReportService {
  final ApiClient _api;

  ReportService({ApiClient? api}) : _api = api ?? ApiClient();

  Future<CivicReport> submitReport({
    required IssueCategory category,
    required String description,
    required double lat,
    required double lng,
    required String photoPath,
    String? addressLabel,
    String? cityId,
  }) async {
    final fields = <String, String>{
      'category': category.apiValue,
      'description': description.trim(),
      'lat': lat.toString(),
      'lng': lng.toString(),
    };
    if (addressLabel != null && addressLabel.trim().isNotEmpty) {
      fields['addressLabel'] = addressLabel.trim();
    }
    if (cityId != null && cityId.trim().isNotEmpty) {
      fields['cityId'] = cityId.trim();
    }

    final data = await _api.postMultipart(
      '/reports',
      fields: fields,
      fileField: 'photo',
      filePath: photoPath,
    );
    return CivicReport.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<List<CivicReport>> fetchMyReports({int page = 0, int size = 25}) async {
    final data = await _api.get(
      '/reports/my',
      query: {'page': page.toString(), 'size': size.toString()},
    );
    List<dynamic> items = const [];
    if (data is List) {
      items = data;
    } else if (data is Map && data['content'] is List) {
      items = data['content'] as List;
    }
    return items
        .whereType<Map>()
        .map((e) => CivicReport.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<Map<String, dynamic>> analyzeReport(String reportId) async {
    final data = await _api.post('/reports/$reportId/analyze');
    return Map<String, dynamic>.from(data as Map? ?? const {});
  }
}

class NotificationService {
  final ApiClient _api;

  NotificationService({ApiClient? api}) : _api = api ?? ApiClient();

  Future<List<AppNotification>> fetchNotifications() async {
    final data = await _api.get('/notifications', query: {'size': '30'});
    List<dynamic> items = const [];
    if (data is List) {
      items = data;
    } else if (data is Map && data['content'] is List) {
      items = data['content'] as List;
    }
    return items
        .whereType<Map>()
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> markRead(String id) async {
    await _api.patch('/notifications/$id/read');
  }
}

class HealthService {
  final ApiClient _api;

  HealthService({ApiClient? api}) : _api = api ?? ApiClient();

  Future<HealthStatus> checkHealth() async {
    final data = await _api.get('/health');
    return HealthStatus.fromJson(Map<String, dynamic>.from(data as Map));
  }
}
