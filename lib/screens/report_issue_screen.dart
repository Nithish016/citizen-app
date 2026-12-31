import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../config/app_config.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../services/civic_services.dart';
import '../theme/app_theme.dart';

class ReportIssueScreen extends StatefulWidget {
  final VoidCallback onSubmitted;

  const ReportIssueScreen({super.key, required this.onSubmitted});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _picker = ImagePicker();
  final _reportService = ReportService();

  IssueCategory _category = IssueCategory.potholeRoad;
  XFile? _photo;
  double _lat = AppConfig.defaultLat;
  double _lng = AppConfig.defaultLng;
  bool _gpsCaptured = false;
  bool _submitting = false;

  @override
  void dispose() {
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final file = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (file != null && mounted) {
      setState(() => _photo = file);
    }
  }

  Future<void> _captureGps() async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showSnack('Enable GPS / Location services first.');
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showSnack('Location permission denied.');
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
          _gpsCaptured = true;
        });
      }
    } catch (e) {
      _showSnack('Could not capture GPS: $e');
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_photo == null) {
      _showSnack('Please attach a photo of the civic issue.');
      return;
    }

    setState(() => _submitting = true);
    try {
      final userCity = context.read<AuthProvider>().user?.cityId;
      await _reportService.submitReport(
        category: _category,
        description: _descriptionController.text,
        lat: _lat,
        lng: _lng,
        photoPath: _photo!.path,
        addressLabel: _addressController.text,
        cityId: userCity ?? AppConfig.defaultCityId,
      );
      if (!mounted) return;
      _descriptionController.clear();
      _addressController.clear();
      setState(() => _photo = null);
      _showSnack('Report submitted successfully!');
      widget.onSubmitted();
    } catch (e) {
      _showSnack('Submit failed: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report Civic Issue')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<IssueCategory>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Issue Category',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: IssueCategory.values
                    .map(
                      (c) => DropdownMenuItem<IssueCategory>(
                        value: c,
                        child: Text(c.label),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _category = v);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description (min 15 characters)',
                  hintText:
                      'Describe the hazard, size, and exact impact on commuters...',
                ),
                validator: (v) => (v ?? '').trim().length < 15
                    ? 'Please enter at least 15 characters'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Landmark / Street Address (optional)',
                  prefixIcon: Icon(Icons.place_outlined),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _gpsCaptured
                                ? 'GPS: ${_lat.toStringAsFixed(5)}, ${_lng.toStringAsFixed(5)}'
                                : 'Default city coords (tap GPS)',
                            style: TextStyle(
                              fontSize: 13,
                              color: _gpsCaptured
                                  ? AppTheme.successGreen
                                  : AppTheme.textSecondary,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _captureGps,
                            icon: const Icon(Icons.my_location_rounded),
                            label: const Text('Use GPS'),
                          ),
                        ],
                      ),
                      const Divider(),
                      if (_photo != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_photo!.path),
                            height: 180,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        )
                      else
                        Container(
                          height: 110,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppTheme.bgElevated,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Attach photo evidence (required)',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickPhoto(ImageSource.camera),
                              icon: const Icon(Icons.camera_alt_outlined),
                              label: const Text('Camera'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _pickPhoto(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Gallery'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.bgPrimary,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_submitting ? 'Submitting...' : 'Submit Report'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
