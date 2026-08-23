import 'dart:ui';

/// Represents an individual tracing stroke path segment for a letter or number.
class TracingStroke {
  final int id;
  final List<Offset> points;
  final double tolerance;
  final double minimumProgress;
  final bool isReversedAllowed;

  TracingStroke({
    required this.id,
    required this.points,
    this.tolerance = 26.0,
    this.minimumProgress = 0.85,
    this.isReversedAllowed = false,
  });

  Offset get startPoint => points.isNotEmpty ? points.first : Offset.zero;
  Offset get endPoint => points.isNotEmpty ? points.last : Offset.zero;
  int get pointCount => points.length;
}

/// Configuration containing all ordered strokes for tracing a character.
class LetterTracingConfig {
  final String character;
  final List<TracingStroke> strokes;
  final double guidanceDurationSeconds;

  LetterTracingConfig({
    required this.character,
    required this.strokes,
    this.guidanceDurationSeconds = 2.8,
  });

  int get totalStrokes => strokes.length;
}
