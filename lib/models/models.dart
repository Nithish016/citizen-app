enum IssueCategory {
  potholeRoad('POTHOLE_ROAD', 'Pothole / Road Damage'),
  garbage('GARBAGE', 'Garbage / Sanitation'),
  waterLeakage('WATER_LEAKAGE', 'Water Leakage'),
  blockedDrainage('BLOCKED_DRAINAGE', 'Blocked Drainage'),
  brokenStreetlight('BROKEN_STREETLIGHT', 'Broken Streetlight'),
  otherInfrastructure('OTHER_INFRASTRUCTURE', 'Other Infrastructure');

  final String apiValue;
  final String label;
  const IssueCategory(this.apiValue, this.label);

  static IssueCategory fromApi(String? value) {
    return IssueCategory.values.firstWhere(
      (c) => c.apiValue == (value ?? '').toUpperCase(),
      orElse: () => IssueCategory.otherInfrastructure,
    );
  }
}

class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String role;
  final String? cityId;
  final String? preferredLanguage;

  const UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    required this.role,
    this.cityId,
    this.preferredLanguage,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: json['phone']?.toString(),
      role: (json['role'] ?? 'CITIZEN').toString(),
      cityId: json['cityId']?.toString(),
      preferredLanguage: json['preferredLanguage']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'role': role,
    'cityId': cityId,
    'preferredLanguage': preferredLanguage,
  };
}

class AuthResult {
  final String token;
  final UserProfile user;

  const AuthResult({required this.token, required this.user});

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      token: (json['token'] ?? '').toString(),
      user: UserProfile.fromJson(
        Map<String, dynamic>.from(json['user'] as Map? ?? const {}),
      ),
    );
  }
}

class IncidentSummary {
  final String id;
  final String title;
  final String description;
  final String category;
  final String status;
  final String priority;
  final double? lat;
  final double? lng;
  final String? addressLabel;
  final String? cityId;
  final int reportCount;
  final double? distanceMeters;
  final DateTime? createdAt;
  final String? thumbnailUrl;

  const IncidentSummary({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.status,
    required this.priority,
    this.lat,
    this.lng,
    this.addressLabel,
    this.cityId,
    this.reportCount = 1,
    this.distanceMeters,
    this.createdAt,
    this.thumbnailUrl,
  });

  factory IncidentSummary.fromJson(Map<String, dynamic> json) {
    final location = json['location'] is Map
        ? Map<String, dynamic>.from(json['location'] as Map)
        : const <String, dynamic>{};
    final double? lat = _toDouble(
      json['latitude'] ?? json['lat'] ?? location['lat'] ?? location['latitude'],
    );
    final double? lng = _toDouble(
      json['longitude'] ??
          json['lng'] ??
          location['lng'] ??
          location['longitude'],
    );
    final cat = (json['category'] ?? 'OTHER_INFRASTRUCTURE').toString();
    final rawTitle = (json['title'] ?? '').toString().trim();

    return IncidentSummary(
      id: (json['id'] ?? '').toString(),
      title: rawTitle.isNotEmpty ? rawTitle : IssueCategory.fromApi(cat).label,
      description: (json['description'] ?? json['summary'] ?? '').toString(),
      category: cat,
      status: (json['status'] ?? 'OPEN').toString(),
      priority: (json['priority'] ?? json['priorityLevel'] ?? 'MEDIUM')
          .toString(),
      lat: lat,
      lng: lng,
      addressLabel: (json['addressLabel'] ?? json['wardName'] ?? json['cityId'])
          ?.toString(),
      cityId: json['cityId']?.toString(),
      reportCount: _toInt(json['reportCount'] ?? json['corroborationCount'], 1),
      distanceMeters: _toDouble(json['distanceMeters']),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
      thumbnailUrl: (json['thumbnailUrl'] ?? json['imageUrl'])?.toString(),
    );
  }
}

class CivicReport {
  final String id;
  final String category;
  final String description;
  final String status;
  final String? addressLabel;
  final String? incidentId;
  final double? lat;
  final double? lng;
  final DateTime? createdAt;

  const CivicReport({
    required this.id,
    required this.category,
    required this.description,
    required this.status,
    this.addressLabel,
    this.incidentId,
    this.lat,
    this.lng,
    this.createdAt,
  });

  factory CivicReport.fromJson(Map<String, dynamic> json) {
    return CivicReport(
      id: (json['id'] ?? '').toString(),
      category: (json['category'] ?? 'OTHER_INFRASTRUCTURE').toString(),
      description: (json['description'] ?? '').toString(),
      status: (json['status'] ?? 'SUBMITTED').toString(),
      addressLabel: json['addressLabel']?.toString(),
      incidentId: json['incidentId']?.toString(),
      lat: _toDouble(json['latitude'] ?? json['lat']),
      lng: _toDouble(json['longitude'] ?? json['lng']),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
    );
  }
}

class AppNotification {
  final String id;
  final String title;
  final String message;
  final bool read;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Notification').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      read: json['read'] == true || json['isRead'] == true,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()),
    );
  }
}

class HealthStatus {
  final bool up;
  final String status;
  final String environment;
  final String databaseProvider;
  final String databaseStatus;

  const HealthStatus({
    required this.up,
    required this.status,
    required this.environment,
    required this.databaseProvider,
    required this.databaseStatus,
  });

  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    final db = json['database'] is Map
        ? Map<String, dynamic>.from(json['database'] as Map)
        : const <String, dynamic>{};
    final status = (json['status'] ?? 'DOWN').toString();
    return HealthStatus(
      up: status.toUpperCase() == 'UP',
      status: status,
      environment: (json['environment'] ?? 'unknown').toString(),
      databaseProvider: (db['provider'] ?? 'unknown').toString(),
      databaseStatus: (db['status'] ?? 'unknown').toString(),
    );
  }
}

double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int _toInt(dynamic value, int fallback) {
  if (value == null) return fallback;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? fallback;
}
