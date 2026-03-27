class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // 'participant' or 'organizer'
  final String university;
  final String profileImage;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.university,
    required this.profileImage,
  });
}

class Event {
  final String id;
  final String name;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final String location;
  final String type; // 'lunch', 'breakfast', 'dinner', 'entry'

  Event({
    required this.id,
    required this.name,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.type,
  });
}

class ScanResult {
  final String status; // 'success', 'denied', 'invalid'
  final String userName;
  final String message;
  final int? remainingMinutes;
  final DateTime scannedTime;

  ScanResult({
    required this.status,
    required this.userName,
    required this.message,
    this.remainingMinutes,
    required this.scannedTime,
  });
}

class Stall {
  final String id;
  final String name;
  final String location;
  final String type; // 'food', 'entry', 'activity'
  final bool isActive;

  Stall({
    required this.id,
    required this.name,
    required this.location,
    required this.type,
    required this.isActive,
  });
}
