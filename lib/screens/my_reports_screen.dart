import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/models.dart';
import '../services/civic_services.dart';
import '../theme/app_theme.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key});

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  final _reportService = ReportService();
  List<CivicReport> _reports = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _reportService.fetchMyReports();
      if (mounted) setState(() => _reports = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _analyze(String reportId) async {
    try {
      final result = await _reportService.analyzeReport(reportId);
      if (!mounted) return;
      final summary =
          result['summary'] ?? result['explanation'] ?? 'AI analysis completed.';
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppTheme.bgSurface,
          title: const Text('AI Analysis Result'),
          content: Text(summary.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('AI analysis unavailable: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('MMM d, y • HH:mm');
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Reports'),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    _error!,
                    style: const TextStyle(color: AppTheme.dangerRed),
                  ),
                ],
              )
            : _reports.isEmpty
            ? ListView(
                padding: const EdgeInsets.all(24),
                children: const [
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'You have not submitted any reports yet. Tap the Report tab to submit photo evidence.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _reports.length,
                itemBuilder: (_, index) {
                  final r = _reports[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  IssueCategory.fromApi(r.category).label,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              Chip(
                                label: Text(
                                  r.status,
                                  style: const TextStyle(fontSize: 11),
                                ),
                                backgroundColor: AppTheme.statusColor(
                                  r.status,
                                ).withValues(alpha: 0.2),
                                side: BorderSide.none,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            r.description,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          if (r.createdAt != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              df.format(r.createdAt!.toLocal()),
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _analyze(r.id),
                              icon: const Icon(Icons.auto_awesome_outlined),
                              label: const Text('AI Analysis'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
