import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/civic_services.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onReportTap;
  final VoidCallback onMapTap;
  final VoidCallback onMyReportsTap;

  const DashboardScreen({
    super.key,
    required this.onReportTap,
    required this.onMapTap,
    required this.onMyReportsTap,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _incidentService = IncidentService();
  final _reportService = ReportService();
  final _healthService = HealthService();

  bool _loading = true;
  String? _error;
  List<IncidentSummary> _incidents = const [];
  int _myReportsCount = 0;
  HealthStatus? _health;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        _incidentService.fetchIncidents(size: 10),
        _reportService.fetchMyReports(size: 50),
        _healthService.checkHealth(),
      ]);
      if (!mounted) return;
      setState(() {
        _incidents = results[0] as List<IncidentSummary>;
        _myReportsCount = (results[1] as List<CivicReport>).length;
        _health = results[2] as HealthStatus;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('GroundTruth AI'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadData,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome, ${user?.fullName.split(' ').first ?? 'Citizen'}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Report civic hazards with photo evidence and GPS to help your city respond faster.',
                      style: TextStyle(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton.icon(
                      onPressed: widget.onReportTap,
                      icon: const Icon(Icons.add_a_photo_rounded),
                      label: const Text('Report an Issue'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    label: 'My Reports',
                    value: '$_myReportsCount',
                    icon: Icons.assignment_turned_in_outlined,
                    onTap: widget.onMyReportsTap,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatTile(
                    label: 'Live Incidents',
                    value: '${_incidents.length}',
                    icon: Icons.location_on_outlined,
                    onTap: widget.onMapTap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_health != null)
              Card(
                child: ListTile(
                  leading: Icon(
                    _health!.up ? Icons.check_circle : Icons.error_outline,
                    color: _health!.up
                        ? AppTheme.successGreen
                        : AppTheme.dangerRed,
                  ),
                  title: Text('Backend: ${_health!.status}'),
                  subtitle: Text(
                    'Env: ${_health!.environment} • DB: ${_health!.databaseProvider}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Civic Incidents',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                TextButton(
                  onPressed: widget.onMapTap,
                  child: const Text('View Map'),
                ),
              ],
            ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_error != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppTheme.dangerRed),
                  ),
                ),
              )
            else if (_incidents.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No incidents reported yet. Be the first to report an issue in your area!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              )
            else
              ..._incidents.map(
                (incident) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.priorityColor(
                        incident.priority,
                      ).withValues(alpha: 0.2),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: AppTheme.priorityColor(incident.priority),
                      ),
                    ),
                    title: Text(
                      incident.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${incident.status} • ${incident.addressLabel ?? 'City location'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    trailing: Text(
                      incident.priority,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.priorityColor(incident.priority),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppTheme.accentCyan),
              const SizedBox(height: 10),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
