import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../services/hive_service.dart';

class NewCheckInScreen extends StatefulWidget {
  const NewCheckInScreen({super.key});

  @override
  State<NewCheckInScreen> createState() => _NewCheckInScreenState();
}

class _NewCheckInScreenState extends State<NewCheckInScreen> {
  final TextEditingController employeeController = TextEditingController();
  final TextEditingController siteController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();
  final Uuid uuid = const Uuid();

  XFile? selectedImage;
  Uint8List? selectedImageBytes;

  double? latitude;
  double? longitude;

  bool isGettingLocation = false;
  bool isSaving = false;

  // Take or select a photo.
  Future<void> takePhoto() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      // The user cancelled the photo picker.
      if (image == null) {
        return;
      }

      final Uint8List imageBytes = await image.readAsBytes();

      if (!mounted) {
        return;
      }

      setState(() {
        selectedImage = image;
        selectedImageBytes = imageBytes;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to take photo: $error')));
    }
  }

  // Get the user's current GPS location.
  Future<void> getCurrentLocation() async {
    setState(() {
      isGettingLocation = true;
    });

    try {
      final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Location service is disabled. Please enable location.',
        );
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        throw Exception('Location permission was denied.');
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permission is permanently denied. '
          'Please allow location in your browser settings.',
        );
      }

      const LocationSettings locationSettings = LocationSettings(
        accuracy: LocationAccuracy.high,
      );

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: locationSettings,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location captured successfully.')),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Unable to get location: $error')));
    } finally {
      if (mounted) {
        setState(() {
          isGettingLocation = false;
        });
      }
    }
  }

  // Validate the form and save the check-in into Hive.
  Future<void> saveCheckIn() async {
    final String employeeName = employeeController.text.trim();
    final String siteName = siteController.text.trim();
    final String notes = notesController.text.trim();

    if (employeeName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the employee name.')),
      );
      return;
    }

    if (siteName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter the site name.')),
      );
      return;
    }

    if (selectedImageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please take a photo before saving.')),
      );
      return;
    }

    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please get your current location before saving.'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await HiveService.saveCheckIn(
        id: uuid.v4(),
        employeeName: employeeName,
        siteName: siteName,
        notes: notes,
        imageBytes: selectedImageBytes!,
        latitude: latitude!,
        longitude: longitude!,
        dateTime: DateTime.now().toIso8601String(),
      );

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Check-in saved successfully.')),
      );

      // Return to the Home screen.
      // "true" tells the Home screen that new data was saved.
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save check-in: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    employeeController.dispose();
    siteController.dispose();
    notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Check-In')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: employeeController,
                decoration: const InputDecoration(
                  labelText: 'Employee Name',
                  hintText: 'Enter employee name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: siteController,
                decoration: const InputDecoration(
                  labelText: 'Site Name',
                  hintText: 'Enter site name',
                  prefixIcon: Icon(Icons.business),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: notesController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Enter check-in notes',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              // Show the photo after it has been selected.
              if (selectedImageBytes != null)
                Container(
                  height: 220,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.memory(selectedImageBytes!, fit: BoxFit.cover),
                ),

              ElevatedButton.icon(
                onPressed: takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: Text(
                  selectedImage == null ? 'Take Photo' : 'Retake Photo',
                ),
              ),

              const SizedBox(height: 12),

              ElevatedButton.icon(
                onPressed: isGettingLocation ? null : getCurrentLocation,
                icon: isGettingLocation
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.location_on),
                label: Text(
                  isGettingLocation
                      ? 'Getting Location...'
                      : 'Get Current Location',
                ),
              ),

              // Show the coordinates after location is captured.
              if (latitude != null && longitude != null)
                Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Location captured\n'
                          'Latitude: '
                          '${latitude!.toStringAsFixed(6)}\n'
                          'Longitude: '
                          '${longitude!.toStringAsFixed(6)}',
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: isSaving ? null : saveCheckIn,
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Text(isSaving ? 'Saving...' : 'Save Check-In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
