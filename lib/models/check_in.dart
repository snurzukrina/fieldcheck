class CheckIn {
  final String id;
  final String employeeName;
  final String siteName;
  final String notes;
  final String? imagePath;
  final double? latitude;
  final double? longitude;
  final DateTime dateTime;

  CheckIn({
    required this.id,
    required this.employeeName,
    required this.siteName,
    required this.notes,
    this.imagePath,
    this.latitude,
    this.longitude,
    required this.dateTime,
  });
}
