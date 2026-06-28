int intValue(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double doubleValue(dynamic value) {
  if (value == null) return 0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

bool boolValue(dynamic value) {
  if (value == null) return false;
  if (value is bool) return value;
  if (value is int) return value == 1;
  final text = value.toString().toLowerCase();
  return text == 'true' || text == '1' || text == 'si' || text == 'sí';
}

String stringValue(dynamic value) {
  if (value == null) return '';
  return value.toString();
}

List<dynamic> listFromResponse(dynamic jsonResponse) {
  if (jsonResponse is List) return jsonResponse;
  if (jsonResponse is Map && jsonResponse['results'] is List) {
    return jsonResponse['results'] as List<dynamic>;
  }
  return [];
}
