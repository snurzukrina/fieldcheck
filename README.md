# FieldCheck — Field Check-In App

FieldCheck is a Flutter application developed for recording employee field check-ins.  
The application allows users to enter employee and site information, capture or select a photo, obtain the current GPS location, and store the check-in locally.

## Features

- Create a new field check-in
- Enter employee name
- Enter site name
- Add optional notes
- Capture or select a photo
- Obtain the current GPS location
- Save check-ins locally using Hive
- View the history of saved check-ins
- View complete check-in details
- Open the saved location in Google Maps
- Delete saved check-ins
- Form validation and error messages
- Camera and location permission handling

## Technologies Used

- Flutter
- Dart
- Hive
- Image Picker
- Geolocator
- URL Launcher
- UUID
- Intl

## Supported Platform

The application was developed and tested using Flutter Web in Google Chrome.

## Project Structure

```text
lib/
├── models/
│   └── check_in.dart
├── screens/
│   ├── detail_screen.dart
│   ├── home_screen.dart
│   └── new_check_in_screen.dart
├── services/
│   └── hive_service.dart
├── utils/
├── widgets/
└── main.dart