/// Lenient readers for Firestore documents, which may be old or hand-edited.
String readString(Object? value, [String fallback = '']) =>
    value is String ? value : fallback;

bool readBool(Object? value, [bool fallback = false]) =>
    value is bool ? value : fallback;

int readInt(Object? value, [int fallback = 0]) =>
    value is num && value.isFinite ? value.round() : fallback;

double? readDouble(Object? value) =>
    value is num && value.isFinite ? value.toDouble() : null;

DateTime? readDate(Object? value) =>
    value is String ? DateTime.tryParse(value) : null;

T readEnum<T extends Enum>(List<T> values, Object? name, T fallback) =>
    values.firstWhere((v) => v.name == name, orElse: () => fallback);
