import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../config/app_config.dart';
import '../models/models.dart';
import '../services/civic_services.dart';
import '../theme/app_theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _mapController = MapController();
  final _incidentService = IncidentService();

  LatLng _center = const LatLng(AppConfig.defaultLat, AppConfig.defaultLng);
  List<IncidentSummary> _incidents = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadMapIncidents();
  }

  Future<void> _loadMapIncidents() async {
    setState(() => _loading = true);
    try {
      final list = await _incidentService.fetchMapIncidents();
      if (mounted) setState(() => _incidents = list);
    } catch (_) {
      // Keep current markers if offline
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _recenterToGps() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      final next = LatLng(pos.latitude, pos.longitude);
      setState(() => _center = next);
      _mapController.move(next, 14.5);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read GPS location')),
        );
      }
    }
  }

  void _showIncidentSheet(IncidentSummary incident) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Chip(
                  label: Text(incident.priority),
                  backgroundColor: AppTheme.priorityColor(
                    incident.priority,
                  ).withValues(alpha: 0.2),
                  side: BorderSide.none,
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(incident.status),
                  backgroundColor: AppTheme.statusColor(
                    incident.status,
                  ).withValues(alpha: 0.2),
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              incident.title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              incident.description.isNotEmpty
                  ? incident.description
                  : 'No description provided.',
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 10),
            Text(
              'Category: ${IssueCategory.fromApi(incident.category).label}',
              style: const TextStyle(fontSize: 13),
            ),
            if (incident.addressLabel != null)
              Text(
                'Location: ${incident.addressLabel}',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final markers = _incidents
        .where((i) => i.lat != null && i.lng != null)
        .map(
          (i) => Marker(
            point: LatLng(i.lat!, i.lng!),
            width: 40,
            height: 40,
            child: GestureDetector(
              onTap: () => _showIncidentSheet(i),
              child: Icon(
                Icons.location_on,
                size: 38,
                color: AppTheme.priorityColor(i.priority),
              ),
            ),
          ),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Civic Map'),
        actions: [
          IconButton(
            tooltip: 'Refresh pins',
            onPressed: _loadMapIncidents,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: AppConfig.defaultZoom,
            ),
            children: [
              TileLayer(
                urlTemplate: AppConfig.mapTileUrl,
                userAgentPackageName: AppConfig.mapUserAgentPackageName,
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          if (_loading)
            const Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    child: Text('Loading incidents...'),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.bgPrimary.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                '© OpenStreetMap contributors',
                style: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _recenterToGps,
        backgroundColor: AppTheme.accentCyan,
        foregroundColor: AppTheme.bgPrimary,
        child: const Icon(Icons.my_location_rounded),
      ),
    );
  }
}
