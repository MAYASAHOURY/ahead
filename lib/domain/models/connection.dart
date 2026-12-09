import 'package:ahead/domain/core/json.dart';

enum ConnectionType { moodle, calendar }

enum ConnectionStatus { connected, disconnected, error }

/// PRD §11 ERD `CONNECTION` (id, userId, type, tokenEncrypted, lastSync).
///
/// **Security:** `tokenEncrypted` is deliberately **not** part of this
/// client-visible model. Tokens are validated and stored encrypted only on the
/// server (NFR-4), and the app only ever sees the connection's status.
final class Connection {
  const Connection({
    required this.id,
    required this.userId,
    required this.type,
    required this.status,
    this.lastSync,
  });

  factory Connection.fromJson(Json json) => Connection(
    id: json['id']! as String,
    userId: json['userId']! as String,
    type: enumFromJson(ConnectionType.values, json['type']),
    status: enumFromJson(ConnectionStatus.values, json['status']),
    lastSync: optionalDateFromJson(json['lastSync']),
  );

  final String id;
  final String userId;
  final ConnectionType type;
  final ConnectionStatus status;
  final DateTime? lastSync;

  bool get isConnected => status == ConnectionStatus.connected;

  Connection copyWith({ConnectionStatus? status, DateTime? lastSync}) =>
      Connection(
        id: id,
        userId: userId,
        type: type,
        status: status ?? this.status,
        lastSync: lastSync ?? this.lastSync,
      );

  Json toJson() => {
    'id': id,
    'userId': userId,
    'type': type.name,
    'status': status.name,
    'lastSync': lastSync == null ? null : dateToJson(lastSync!),
  };

  @override
  bool operator ==(Object other) =>
      other is Connection &&
      other.id == id &&
      other.userId == userId &&
      other.type == type &&
      other.status == status &&
      other.lastSync == lastSync;

  @override
  int get hashCode => Object.hash(id, userId, type, status, lastSync);

  @override
  String toString() => 'Connection(${type.name}, ${status.name})';
}

/// A course offered for import after a Moodle token is validated (FR-2, US-1).
final class MoodleCourseOption {
  const MoodleCourseOption({required this.moodleId, required this.name});

  final String moodleId;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is MoodleCourseOption &&
      other.moodleId == moodleId &&
      other.name == name;

  @override
  int get hashCode => Object.hash(moodleId, name);

  @override
  String toString() => 'MoodleCourseOption($moodleId, $name)';
}
