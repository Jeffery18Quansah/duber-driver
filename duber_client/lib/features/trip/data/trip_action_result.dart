/// Relevant fields returned by the backend for driver trip actions.
class TripActionResult {
  const TripActionResult({
    this.status,
    this.secretCodeWord,
    this.instructions,
    this.totalFare,
  });

  final String? status;
  final String? secretCodeWord;
  final String? instructions;
  final double? totalFare;

  factory TripActionResult.fromJson(Map<String, dynamic> json) {
    final trip = _mapValue(json['trip']);
    return TripActionResult(
      status: json['status'] as String?,
      secretCodeWord: json['secretCodeWord'] as String? ??
          trip?['secret_code_word'] as String?,
      instructions: json['instructions'] as String?,
      totalFare: _parseNumber(
        json['totalFare'] ?? trip?['totalFare'] ?? trip?['fare'],
      ),
    );
  }
}

double? _parseNumber(Object? value) {
  if (value is num && value.isFinite) return value.toDouble();
  if (value is String) {
    final parsed = double.tryParse(value.trim());
    if (parsed != null && parsed.isFinite) return parsed;
  }
  return null;
}

Map<String, dynamic>? _mapValue(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return null;
}
