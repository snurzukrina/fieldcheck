# 📱 FieldCheck – Field Check-In App

FieldCheck is a Flutter Web application developed as a technical assessment to simplify employee field check-ins. The application enables users to record field visits by entering employee and site information, capturing or selecting a photo, obtaining the current GPS location, and storing the information locally using Hive.

---

# ✨ Features

- ✅ Create a new field check-in
- ✅ Enter employee name
- ✅ Enter site name
- ✅ Add optional notes
- ✅ Capture or select a photo
- ✅ Obtain current GPS location
- ✅ Store data locally using Hive Database
- ✅ View check-in history
- ✅ View complete check-in details
- ✅ Open saved location in Google Maps
- ✅ Delete saved check-ins
- ✅ Form validation
- ✅ Camera and location permission handling

---

# 🛠 Technologies Used

| Technology | Purpose |
|------------|---------|
| Flutter | Cross-platform UI framework |
| Dart | Programming language |
| Hive | Local database |
| Image Picker | Capture or select photos |
| Geolocator | Retrieve GPS location |
| URL Launcher | Open Google Maps |
| UUID | Generate unique IDs |
| Intl | Date and time formatting |

---

# 💻 Supported Platform

This application was developed and tested using:

- Flutter Web
- Google Chrome
- Windows 11

---

# 📂 Project Structure

```text
lib/
├── models/
│   └── check_in.dart
│
├── screens/
│   ├── home_screen.dart
│   ├── new_check_in_screen.dart
│   └── detail_screen.dart
│
├── services/
│   └── hive_service.dart
│
├── utils/
│
├── widgets/
│
└── main.dart
```

---

# 🚀 Getting Started

## Clone the Repository

```bash
git clone https://github.com/snurzukrina/fieldcheck.git
```

## Navigate to the Project

```bash
cd fieldcheck
```

## Install Dependencies

```bash
flutter pub get
```

## Run the Application

```bash
flutter run -d chrome
```

---

# 📖 How to Use

1. Open the application.
2. Click **New Check-In**.
3. Enter the employee name.
4. Enter the site name.
5. Add notes (optional).
6. Capture or select a photo.
7. Click **Get Current Location**.
8. Save the check-in.
9. View saved records on the Home Screen.
10. Open a record to view complete details.
11. Open the saved location in Google Maps.
12. Delete the record if required.

---

# 📸 Application Walkthrough

The screenshots below demonstrate the complete workflow of the FieldCheck application.

---

## 1. Home Screen

The Home Screen displays all saved field check-ins and provides access to create a new record.

![Home Screen](screenshots/home_screen.png.jpg)

---

## 2. New Check-In Screen

Users enter employee information, site information, notes, capture or select a photo, and obtain the current GPS location before saving the record.

![New Check-In](screenshots/new_checkin.png.jpg)

---

## 3. Check-In History

After a check-in is saved, it appears in the history list for quick access.

![Check-In List](screenshots/checkin_list.jpg)

---

## 4. Detail Screen

The Detail Screen displays all recorded information including the employee details, site information, notes, captured image, GPS coordinates, and date/time.

![Detail Screen](screenshots/detail_screen.png.jpg)

---

## 5. Google Maps Integration

Users can open the saved GPS coordinates directly in Google Maps.

![Google Maps](screenshots/google_maps.png.jpg)

---

## 6. Delete Check-In

Before deleting a record, the application displays a confirmation dialog to prevent accidental deletion.

![Delete Confirmation](screenshots/checkin_delete.png.jpg)

---

# 📦 Local Data Storage

FieldCheck stores all check-ins locally using Hive.

Each record contains:

- Unique Check-In ID
- Employee Name
- Site Name
- Notes
- Captured Photo
- Latitude
- Longitude
- Date & Time

The saved records remain available even after closing and reopening the application on the same device and browser.

---

# 🔒 Permissions

The application requests the following permissions:

- Camera or Photo Library Access
- Device Location Access

These permissions are required for capturing images and retrieving GPS coordinates.

---

# ✅ Input Validation

The application validates that:

- Employee Name is provided
- Site Name is provided
- A photo has been selected
- GPS location has been obtained

Users cannot save a check-in until all required information has been completed.

---

# 👨‍💻 Developer

**Siti Nurzukrina Abdurahaman**

Flutter Technical Assessment Project

GitHub Repository:

https://github.com/snurzukrina/fieldcheck 