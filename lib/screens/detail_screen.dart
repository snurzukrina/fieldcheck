import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/hive_service.dart';

class DetailScreen extends StatelessWidget {
  final Map<String, dynamic> checkIn;

  const DetailScreen({super.key, required this.checkIn});

  Future<void> openGoogleMaps(
    BuildContext context,
    double latitude,
    double longitude,
  ) async {
    final Uri mapsUri = Uri.parse(
      'https://www.google.com/maps/search/?api=1'
      '&query=$latitude,$longitude',
    );

    try {
      final bool opened = await launchUrl(
        mapsUri,
        mode: LaunchMode.externalApplication,
      );

      if (!context.mounted) {
        return;
      }

      if (!opened) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to open Google Maps.')),
        );
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open location: $error')),
      );
    }
  }

  Future<void> deleteCheckIn(BuildContext context) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Check-In'),
          content: const Text('Are you sure you want to delete this check-in?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) {
      return;
    }

    if (shouldDelete != true) {
      return;
    }

    final String id = checkIn['id']?.toString() ?? '';

    if (id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to find the check-in ID.')),
      );
      return;
    }

    try {
      await HiveService.deleteCheckIn(id);

      if (!context.mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete check-in: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String employeeName =
        checkIn['employeeName']?.toString() ?? 'No employee name';

    final String siteName = checkIn['siteName']?.toString() ?? 'No site name';

    final String notes = checkIn['notes']?.toString() ?? '';

    final double? latitude = double.tryParse(
      checkIn['latitude']?.toString() ?? '',
    );

    final double? longitude = double.tryParse(
      checkIn['longitude']?.toString() ?? '',
    );

    final String dateTimeText = checkIn['dateTime']?.toString() ?? '';

    String formattedDate = 'Date unavailable';

    if (dateTimeText.isNotEmpty) {
      final DateTime? dateTime = DateTime.tryParse(dateTimeText);

      if (dateTime != null) {
        formattedDate = DateFormat('dd MMMM yyyy, hh:mm a').format(dateTime);
      }
    }

    final dynamic storedImage = checkIn['imageBytes'];

    Uint8List? imageBytes;

    if (storedImage is Uint8List) {
      imageBytes = storedImage;
    } else if (storedImage is List) {
      imageBytes = Uint8List.fromList(List<int>.from(storedImage));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Check-In Details'),
        actions: [
          IconButton(
            onPressed: () {
              deleteCheckIn(context);
            },
            tooltip: 'Delete check-in',
            icon: const Icon(Icons.delete),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageBytes == null
                    ? const ColoredBox(
                        color: Colors.grey,
                        child: Center(
                          child: Icon(
                            Icons.image_not_supported,
                            size: 70,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : Image.memory(imageBytes, fit: BoxFit.cover),
              ),

              const SizedBox(height: 24),

              Text(
                employeeName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              _DetailItem(
                icon: Icons.business,
                title: 'Site Name',
                value: siteName,
              ),

              _DetailItem(
                icon: Icons.calendar_today,
                title: 'Date and Time',
                value: formattedDate,
              ),

              _DetailItem(
                icon: Icons.notes,
                title: 'Notes',
                value: notes.isEmpty ? 'No notes provided' : notes,
              ),

              _DetailItem(
                icon: Icons.location_on,
                title: 'Location',
                value: latitude == null || longitude == null
                    ? 'Location unavailable'
                    : 'Latitude: ${latitude.toStringAsFixed(6)}\n'
                          'Longitude: ${longitude.toStringAsFixed(6)}',
              ),

              if (latitude != null && longitude != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 12),
                  child: OutlinedButton.icon(
                    onPressed: () {
                      openGoogleMaps(context, latitude, longitude);
                    },
                    icon: const Icon(Icons.map),
                    label: const Text('Open in Google Maps'),
                  ),
                ),

              const SizedBox(height: 12),

              FilledButton.icon(
                onPressed: () {
                  deleteCheckIn(context);
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.delete),
                label: const Text('Delete Check-In'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 26),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                  const SizedBox(height: 5),
                  Text(value, style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
