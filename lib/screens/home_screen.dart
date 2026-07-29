import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../services/hive_service.dart';
import 'detail_screen.dart';
import 'new_check_in_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> openNewCheckInScreen(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const NewCheckInScreen()),
    );
  }

  void openDetailScreen(BuildContext context, Map<String, dynamic> checkIn) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => DetailScreen(checkIn: checkIn)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FieldCheck'), centerTitle: true),
      body: ValueListenableBuilder(
        valueListenable: HiveService.box.listenable(),
        builder: (BuildContext context, Box box, Widget? child) {
          final List<Map<String, dynamic>> checkIns =
              HiveService.getAllCheckIns();

          checkIns.sort((first, second) {
            final DateTime firstDate =
                DateTime.tryParse(first['dateTime']?.toString() ?? '') ??
                DateTime(2000);

            final DateTime secondDate =
                DateTime.tryParse(second['dateTime']?.toString() ?? '') ??
                DateTime(2000);

            return secondDate.compareTo(firstDate);
          });

          if (checkIns.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No check-ins yet',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Press the button below to create one.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: checkIns.length,
            itemBuilder: (context, index) {
              final Map<String, dynamic> checkIn = checkIns[index];

              final String employeeName =
                  checkIn['employeeName']?.toString() ?? 'No employee name';

              final String siteName =
                  checkIn['siteName']?.toString() ?? 'No site name';

              final String dateTimeText = checkIn['dateTime']?.toString() ?? '';

              final DateTime? dateTime = DateTime.tryParse(dateTimeText);

              final String formattedDate = dateTime == null
                  ? 'Date unavailable'
                  : DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);

              final dynamic storedImage = checkIn['imageBytes'];

              Uint8List? imageBytes;

              if (storedImage is Uint8List) {
                imageBytes = storedImage;
              } else if (storedImage is List) {
                imageBytes = Uint8List.fromList(List<int>.from(storedImage));
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    openDetailScreen(context, checkIn);
                  },
                  child: Row(
                    children: [
                      SizedBox(
                        width: 120,
                        height: 120,
                        child: imageBytes == null
                            ? const ColoredBox(
                                color: Colors.grey,
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 40,
                                  color: Colors.white,
                                ),
                              )
                            : Image.memory(imageBytes, fit: BoxFit.cover),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                employeeName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.business, size: 18),
                                  const SizedBox(width: 6),
                                  Expanded(child: Text(siteName)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.access_time, size: 18),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      formattedDate,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: Icon(Icons.arrow_forward_ios, size: 18),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openNewCheckInScreen(context);
        },
        icon: const Icon(Icons.add),
        label: const Text('New Check-In'),
      ),
    );
  }
}
