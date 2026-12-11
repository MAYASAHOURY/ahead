/// Small helpers for the models' JSON round-trips. Dates are stored as
/// ISO-8601 strings in UTC.
typedef Json = Map<String, Object?>;

String dateToJson(DateTime value) => value.toUtc().toIso8601String();

DateTime dateFromJson(Object? value) => DateTime.parse(value! as String);

DateTime? optionalDateFromJson(Object? value) =>
    value == null ? null : DateTime.parse(value as String);

T enumFromJson<T extends Enum>(List<T> values, Object? name) =>
    values.byName(name! as String);

/// Element-wise list equality for the models' `==` implementations.
bool listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
