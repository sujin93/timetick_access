class PunchModel {
  final String userId;
  final String name;
  final DateTime time;
  final double latitude;
  final double longitude;
  final PunchType type;

  PunchModel({
    required this.userId,
    required this.name,
    required this.time,
    required this.latitude,
    required this.longitude,
    required this.type,
  });

  /// Convert to JSON (store enum as string)
  Map<String, dynamic> toJson() => {
    "userId": userId,
    "name": name,
    "time": time.toIso8601String(),
    "lat": latitude,
    "lng": longitude,
    "type": type.name, // checkIn / checkOut
  };

  /// From Hive JSON
  factory PunchModel.fromJson(Map<String, dynamic> json) {
    return PunchModel(
      userId: json['userId'],
      name: json['name'],
      time: DateTime.parse(json['time']),
      latitude: (json['lat'] as num).toDouble(),
      longitude: (json['lng'] as num).toDouble(),
      type: PunchType.values.firstWhere(
            (e) => e.name == (json['type'] ?? 'checkIn'),
        orElse: () => PunchType.checkIn,
      ),
    );
  }
}

enum PunchType { checkIn, checkOut }
