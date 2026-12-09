import 'package:ahead/domain/core/json.dart';

/// PRD §11 ERD `USER` (id, email, name, settings). The only user type is the
/// student (PRD §04).
final class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.name,
    this.settings = const UserSettings(),
  });

  factory AppUser.fromJson(Json json) => AppUser(
    id: json['id']! as String,
    email: json['email']! as String,
    name: json['name']! as String,
    settings: UserSettings.fromJson(json['settings']! as Json),
  );

  final String id;
  final String email;
  final String name;
  final UserSettings settings;

  AppUser copyWith({String? name, UserSettings? settings}) => AppUser(
    id: id,
    email: email,
    name: name ?? this.name,
    settings: settings ?? this.settings,
  );

  Json toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'settings': settings.toJson(),
  };

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.id == id &&
      other.email == email &&
      other.name == name &&
      other.settings == settings;

  @override
  int get hashCode => Object.hash(id, email, name, settings);

  @override
  String toString() => 'AppUser($id)';
}

/// `USER.settings`: per-type notification switches (FR-15). All on by default.
final class UserSettings {
  const UserSettings({
    this.notifyAssignments = true,
    this.notifySummaryReady = true,
    this.notifyMoodleChanges = true,
  });

  factory UserSettings.fromJson(Json json) => UserSettings(
    notifyAssignments: json['notifyAssignments']! as bool,
    notifySummaryReady: json['notifySummaryReady']! as bool,
    notifyMoodleChanges: json['notifyMoodleChanges']! as bool,
  );

  final bool notifyAssignments;
  final bool notifySummaryReady;
  final bool notifyMoodleChanges;

  UserSettings copyWith({
    bool? notifyAssignments,
    bool? notifySummaryReady,
    bool? notifyMoodleChanges,
  }) => UserSettings(
    notifyAssignments: notifyAssignments ?? this.notifyAssignments,
    notifySummaryReady: notifySummaryReady ?? this.notifySummaryReady,
    notifyMoodleChanges: notifyMoodleChanges ?? this.notifyMoodleChanges,
  );

  Json toJson() => {
    'notifyAssignments': notifyAssignments,
    'notifySummaryReady': notifySummaryReady,
    'notifyMoodleChanges': notifyMoodleChanges,
  };

  @override
  bool operator ==(Object other) =>
      other is UserSettings &&
      other.notifyAssignments == notifyAssignments &&
      other.notifySummaryReady == notifySummaryReady &&
      other.notifyMoodleChanges == notifyMoodleChanges;

  @override
  int get hashCode =>
      Object.hash(notifyAssignments, notifySummaryReady, notifyMoodleChanges);
}
