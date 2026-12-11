import 'package:flutter/material.dart';

import 'models/case_models.dart';

/// Shared colors / text styles for the typewriter-dossier detective look.
class UiTheme {
  UiTheme._();

  /// Clean typewriter face for body copy.
  static const String bodyFamily = 'CourierPrime';

  /// Distressed typewriter face for titles, stamps and labels.
  static const String displayFamily = 'SpecialElite';

  static const Color ink = Color(0xFF2B1B12); // text on parchment
  static const Color inkSoft = Color(0xFF6B4A33);
  static const Color rust = Color(0xFFB5481C);
  static const Color wood = Color(0xFFB4601F);
  static const Color woodDark = Color(0xFF4A2410);
  static const Color parchment = Color(0xFFFBE8C4);
  static const Color parchmentDeep = Color(0xFFEBCB92);

  static Color gradeColor(TagGrade g) => switch (g) {
        TagGrade.optimal => const Color(0xFF2E7D32),
        TagGrade.partial => const Color(0xFFB7791F),
        TagGrade.offTopic => const Color(0xFF6A4C93),
        TagGrade.wrong => const Color(0xFFB3261E),
      };

  /// Context & Evidence Reading verdict colour. Deliberately distinct from the
  /// plain grade colours: a "grammar valid" answer is amber (right grammar,
  /// wrong target) and a tricky-trap failure is violet rather than pure red.
  static Color evaluationColor(TagEvaluationStatus status) => switch (status) {
        TagEvaluationStatus.caseOptimal => const Color(0xFF2E7D32),
        TagEvaluationStatus.grammarValidOnly => const Color(0xFFC58A16),
        TagEvaluationStatus.trickyTrapFail => const Color(0xFF7A4FBE),
        TagEvaluationStatus.polarityOrAuxErr => const Color(0xFFB3261E),
      };

  static TextStyle text({
    double size = 34,
    FontWeight weight = FontWeight.w700,
    Color color = ink,
    double height = 1.25,
    double letterSpacing = 0,
    String? family,
    FontStyle style = FontStyle.normal,
  }) =>
      TextStyle(
        fontFamily: family ?? bodyFamily,
        fontSize: size,
        fontWeight: weight,
        fontStyle: style,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  /// Display style for case titles, speaker tags, stamps and buttons.
  static TextStyle display({
    double size = 34,
    FontWeight weight = FontWeight.w400,
    Color color = ink,
    double height = 1.15,
    double letterSpacing = 1.5,
  }) =>
      text(
        size: size,
        weight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        family: displayFamily,
      );

  /// White text with a dark outline - readable over the busy background.
  static TextStyle outlined(
          {double size = 30, FontWeight weight = FontWeight.w400}) =>
      TextStyle(
        fontFamily: displayFamily,
        fontSize: size,
        fontWeight: weight,
        color: Colors.white,
        letterSpacing: 2,
        shadows: const [
          Shadow(color: Colors.black, offset: Offset(2, 2)),
          Shadow(color: Colors.black, offset: Offset(-2, 2)),
          Shadow(color: Colors.black, offset: Offset(2, -2)),
          Shadow(color: Colors.black, offset: Offset(-2, -2)),
        ],
      );

  static String img(String path) => 'assets/images/$path';
}
