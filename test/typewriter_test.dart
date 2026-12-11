import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_detective_game/audio/interrogation_audio_controller.dart';
import 'package:my_detective_game/game/models/case_models.dart';
import 'package:my_detective_game/ui/widgets/dynamic_typewriter_text.dart';

void main() {
  group('typewriter cadence', () {
    test('suspect stances map to the designed juice profiles', () {
      expect(
        TypewriterCadence.forSpeaker(SpeakerType.suspect, SuspectStance.calm),
        TypewriterCadence.skeptical,
      );
      expect(
        TypewriterCadence.forSpeaker(
            SpeakerType.suspect, SuspectStance.laughing),
        TypewriterCadence.skeptical,
      );
      expect(
        TypewriterCadence.forSpeaker(
          SpeakerType.suspect,
          SuspectStance.hesitant,
        ),
        TypewriterCadence.nervous,
      );
      expect(
        TypewriterCadence.forSpeaker(
          SpeakerType.suspect,
          SuspectStance.panicked,
        ),
        TypewriterCadence.panicked,
      );
      expect(
        TypewriterCadence.forSpeaker(
          SpeakerType.suspect,
          SuspectStance.confessed,
        ),
        TypewriterCadence.sad,
      );
    });

    test('detective always types calmly', () {
      for (final stance in SuspectStance.values) {
        expect(
          TypewriterCadence.forSpeaker(SpeakerType.detective, stance),
          TypewriterCadence.skeptical,
        );
      }
    });

    test('profile timings match the spec', () {
      expect(TypewriterCadence.skeptical.characterMs, 42);
      expect(TypewriterCadence.nervous.characterMs, 35);
      expect(TypewriterCadence.nervous.punctuationMs, 180);
      expect(TypewriterCadence.nervous.jitterPx, 0.8);
      expect(TypewriterCadence.panicked.characterMs, 22);
      expect(TypewriterCadence.panicked.jitterPx, 1.5);
      expect(TypewriterCadence.sad.characterMs, 65);
      expect(TypewriterCadence.sad.sentenceMs, 320);
    });
  });

  group('typewriter controller', () {
    test('starts idle and reports typing state', () {
      final controller = DynamicTypewriterController();
      expect(controller.isDone, isTrue);
      expect(controller.isTyping, isFalse);

      controller.reportState(typing: true);
      expect(controller.isTyping, isTrue);
      expect(controller.isDone, isFalse);

      controller.reportState(typing: false);
      expect(controller.isDone, isTrue);
    });

    test('skipToEnd notifies without selecting an answer', () {
      final controller = DynamicTypewriterController();
      var notified = 0;
      controller.addListener(() => notified++);
      controller.skipToEnd();
      controller.skipToEnd();
      expect(controller.skipCount, 2);
      expect(notified, 2);
    });
  });

  testWidgets('skip-to-end reveals the full line and strips *emphasis* marks',
      (tester) async {
    final controller = DynamicTypewriterController();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DynamicTypewriterText(
            text: 'You *never* came at midnight.',
            speaker: SpeakerType.suspect,
            stance: SuspectStance.hesitant,
            controller: controller,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 20));
    expect(controller.isDone, isFalse);

    controller.skipToEnd();
    await tester.pump();

    expect(controller.isDone, isTrue);
    expect(
      find.textContaining('You never came at midnight.', findRichText: true),
      findsOneWidget,
    );
  });
}
