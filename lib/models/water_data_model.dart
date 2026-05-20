class WaterDataModel {
  final String? id;
  final double pH;
  final double turbidity;
  final double temperature;
  final String status;
  final DateTime timestamp;

  WaterDataModel({
    this.id,
    required this.pH,
    required this.turbidity,
    required this.temperature,
    required this.status,
    required this.timestamp,
  });

  factory WaterDataModel.fromMap(Map<String, dynamic> map, String id) {
    return WaterDataModel(
      id: id,
      pH: (map['pH'] ?? 0.0).toDouble(),
      turbidity: (map['turbidity'] ?? 0.0).toDouble(),
      temperature: (map['temperature'] ?? 0.0).toDouble(),
      status: map['status'] ?? 'UNKNOWN',
      timestamp: map['timestamp'] != null
          ? (map['timestamp']).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'pH': pH,
      'turbidity': turbidity,
      'temperature': temperature,
      'status': status,
      'timestamp': timestamp,
    };
  }
}