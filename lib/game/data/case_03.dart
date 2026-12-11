import '../models/case_models.dart';

/// Case 03 - "The Grand Reserve Job" (BOSS CASE).
///
/// The biggest case in the city: nine hundred gold bars were drilled out of
/// the Grand Reserve, the largest money vault in the country. The trail leads
/// straight to Marcus "Mack" Vale - the detective's oldest friend.
///
/// This is the Context & Evidence Reading case. Every turn declares the claim
/// under attack and the evidence that carries it, and every option is scored on
/// two axes: grammar (TagGrade) and case context (TagEvaluationStatus). A
/// grammatically correct tag that chases a red herring only scores Partial.
///
/// Boss tuning:
/// - eight turns instead of six, confession at 240 pressure;
/// - the suspect shakes off 5 pressure at the start of every turn (composure),
///   so a single early lead is never enough;
/// - every main turn has a laughing alternate after a slip.
///
/// Win: pressure 240. Lose: HP 0 or out of questions.
/// Pressure: Case-Optimal +40 (x2 with Intimidate), Grammar-Valid +20,
/// Tricky-Trap -5, Polarity/Aux error -10.
const CaseData case03 = CaseData(
  code: 'CASE 03',
  title: 'The Grand Reserve Job',
  boss: true,
  backgroundAsset: 'background/level 3.png',
  cutsceneAsset: 'assets/video/Case03_The_Grand_Reserve_Job_EPIC.mp4',
  confessThreshold: 240,
  pressureDecayPerTurn: 5,
  spriteAssets: {
    SuspectStance.calm: 'characters/Detektif Noir Sombong Bergaya Stiker.png',
    SuspectStance.hesitant:
        'characters/Detektif Noir Cemas dengan Mantel Ungu.png',
    SuspectStance.panicked: 'characters/Detektif Panik dalam Pose Terkejut.png',
    SuspectStance.laughing: 'characters/Detektif Noir Tertawa Jahat.png',
    SuspectStance.confessed: 'characters/Detektif Noir Mengangkat Bahu.png',
  },
  portraitAssets: {
    SuspectStance.calm:
        'assets/images/characters/Detektif Noir Sombong Bergaya Stiker.png',
    SuspectStance.hesitant:
        'assets/images/characters/Detektif Noir Cemas dengan Mantel Ungu.png',
    SuspectStance.panicked:
        'assets/images/characters/Detektif Panik dalam Pose Terkejut.png',
    SuspectStance.laughing:
        'assets/images/characters/Detektif Noir Tertawa Jahat.png',
    SuspectStance.confessed:
        'assets/images/characters/Detektif Noir Mengangkat Bahu.png',
  },
  briefing: 'The Grand Reserve - the largest money vault in the country - was '
      'sabotaged from the inside last night: alarms cut, cameras looped, and '
      'nine hundred gold bars drilled out from below. The drill bit carries a '
      'serial number from an old workshop on Ninth Street, and the tunnel '
      'blueprint is drawn in neat, familiar handwriting. Marcus "Mack" Vale, '
      'your oldest friend, is sitting across from you. He knows every trick '
      'you know. Track the active claim, check the Case File, and make him '
      'confess with the right Tag Questions.',
  alibi: '"I was at my bar on Ninth Street until closing. Ask anyone. I have '
      'not been near the Reserve in years - not since we were kids."',
  evidence: [
    Evidence(
      title: 'Workshop Drill Bit',
      description:
          'The diamond drill bit that cut the tunnel floor is stamped with the '
          'serial number from Mack\'s old workshop.',
    ),
    Evidence(
      title: 'Shared Blueprint',
      description:
          'The tunnel blueprint is drawn in the same hand as the birthday card '
          'he sent you last spring, with the inner vault marked twice.',
      unlockTurn: 1,
    ),
    Evidence(
      title: 'Two Coffee Cups',
      description:
          'Two cups in the back room of his bar: one has his prints, the other '
          'belongs to a Grand Reserve night guard.',
      unlockTurn: 1,
    ),
    Evidence(
      title: 'Burned Ledger',
      description:
          'Half-burned ledger listing all nine hundred bars, with a note: '
          '"For the old days. For us."',
      unlockTurn: 3,
    ),
    Evidence(
      title: 'Old Photograph',
      description:
          'A photo of the two of you at twelve, standing in front of the Grand '
          'Reserve. He still keeps it in his wallet.',
      unlockTurn: 4,
    ),
  ],
  confession:
      '...Yeah. It was me, old friend. I drilled under the Grand Reserve and I '
      'took every bar out of Vault A. I told myself the city owed us - but I '
      'never meant to put you on the other side of that table. I am sorry, '
      'Mack. I mean... I am sorry, detective.',
  rules: [
    'Positive statement -> negative tag; negative statement -> positive tag.',
    'Repeat the same auxiliary or modal: be, have, do, can, must.',
    '"There are" takes "aren\'t there"; "someone" and "nobody" take "they".',
    'Passive voice keeps "be" in the tag: "was opened" -> wasn\'t it?',
    '"Used to" takes "didn\'t". "Hardly" is negative, so its tag is positive.',
    'BOSS CASE: read the ACTIVE TARGET and the Case File, not just the last word.',
  ],
  turns: [
    // ---- Turn 1: Smug - location alibi -----------------------------------
    InterrogationTurn(
      mood: SuspectMood.smug,
      targetType: InterrogationTargetType.locationAlibi,
      targetClaim: 'Mack was inside the Grand Reserve at midnight.',
      targetEvidence: 'Workshop Drill Bit',
      evidenceDecoys: ['Two Coffee Cups', 'Old Photograph'],
      contextNote:
          'The front door is his story. The drill bit from his own workshop is '
          'what puts him at the vault.',
      suspectLine:
          'Detective. You brought me in for this? I run a bar on Ninth Street. '
          'I do not rob gold vaults.',
      detectivePrompt: 'You walked into the Grand Reserve at midnight, ____?',
      options: [
        TagOption(
          'didn\'t you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Past simple "walked" and a positive statement: didn\'t you? It '
              'attacks the midnight alibi the drill bit already undermines.',
          reaction:
              'Walked? Through the front door, with a camera on my face? You '
              'are not thinking, old friend.',
          coach: 'Past simple "walked" -> helper "did". Positive statement -> '
              'didn\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'did you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Grammatical echo, but it only repeats his story back at him '
              'instead of pinning the midnight entry.',
          reaction:
              'Did I? You tell me, detective. You are the one with the badge.',
          coach: 'Same polarity is grammatical but sounds like a guess, so it '
              'presses less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'The tense trap: a present-simple tag on a past-simple claim '
              'slips off the active evidence.',
          reaction: '"Don\'t you?" Present tense? At midnight last night, or '
              'tonight? Pick one.',
          coach:
              '"Don\'t" is present simple; "walked" is past, so use didn\'t.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'weren\'t you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Wrong auxiliary: "walked" is a main verb, so the tag can never '
              'use "were".',
          reaction:
              '"Weren\'t you?" That is the verb to be, not to walk. You used '
              'to be sharper than this.',
          coach: '"Walked" is a normal verb, so the tag uses did, never were.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 2: Nervous - access denial, "have" as main verb ------------
    InterrogationTurn(
      mood: SuspectMood.nervous,
      targetType: InterrogationTargetType.accessDenial,
      targetClaim: 'Mack still holds a master key to the Reserve.',
      targetEvidence: 'Two Coffee Cups',
      evidenceDecoys: ['Workshop Drill Bit', 'Old Photograph'],
      contextNote:
          'He argues about the key, not the coffee cups. The guard\'s cup is '
          'the access he has not explained.',
      suspectLine:
          'I gave that master key back years ago. A key is not a crime, '
          'detective.',
      detectivePrompt: 'You still have a master key to the Reserve, ____?',
      options: [
        TagOption(
          'don\'t you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.haveMainVsAux,
          contextReason:
              '"Have" means possess here, a main verb, so the tag takes "do" - '
              'and the guard\'s cup backs the access.',
          reaction:
              'A key? I - everyone keeps a spare. The bar keeps spares. That '
              'proves nothing.',
          coach:
              '"Have" as a main verb (possess) takes "do": don\'t you? It only '
              'takes "haven\'t" when it is an auxiliary.',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'do you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.haveMainVsAux,
          contextReason:
              'Grammatically fine, but it asks instead of charging him with the '
              'access the cups prove.',
          reaction: 'Do I? You already decided, so why ask me?',
          coach:
              'Same polarity is grammatical but sounds uncertain, so it presses '
              'less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'haven\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.haveMainVsAux,
          contextReason:
              'The classic have trap: this tag treats "have" as an auxiliary, '
              'but here it is the main verb.',
          reaction:
              'Haven\'t I? You are correcting my grammar now? That is not '
              'evidence.',
          coach:
              '"Haven\'t you?" works for "you have seen", not "you have a key". '
              'Possession needs "don\'t".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.haveMainVsAux,
          contextReason:
              'Past tag on a present possession: the claim is about the key he '
              'holds now.',
          reaction:
              'Didn\'t I? I just told you I gave it back years ago. Keep up.',
          coach: 'The statement is present ("have"), so the tag cannot jump to '
              '"did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 3: Angry - indefinite subject ("someone") ------------------
    InterrogationTurn(
      mood: SuspectMood.angry,
      targetType: InterrogationTargetType.logicalContradiction,
      targetClaim: 'A night-shift guard helped Mack inside the Reserve.',
      targetEvidence: 'Two Coffee Cups',
      evidenceDecoys: ['Shared Blueprint', 'Old Photograph'],
      contextNote:
          'Two cups, two people. The guard\'s cup in his back room answers who '
          'switched the cameras off.',
      suspectLine:
          'There are cameras on every wall of that place, and not one of them '
          'shows my face.',
      detectivePrompt: 'Someone on the night shift switched off those cameras, '
          '____?',
      options: [
        TagOption(
          'didn\'t they?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              '"Someone" is an indefinite person, so the tag is "they"; the '
              'guard\'s cup points straight at the night shift.',
          reaction:
              'Cameras? I - I do not know who works nights there. I do not '
              'check the roster.',
          coach:
              'Past simple "switched off" -> "did"; "someone" is referred to as '
              '"they": didn\'t they?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'did they?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              'Grammatical echo: the pronoun is right, but it invites him to '
              'agree instead of confronting the guard link.',
          reaction: 'Did they? Funny how you only noticed after I arrived.',
          coach: 'Same polarity is grammatical but weak - it sounds like a '
              'question, not a charge.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t he?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              'Pronoun trap: "someone" is not a "he". The tag must use "they", '
              'or the claim collapses.',
          reaction:
              '"He?" Who is "he"? "Someone" is not a man in a hat, detective.',
          coach: '"Someone" is referred to as "they", not "he".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'weren\'t they?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              'No "be" in the statement, so "weren\'t" is an auxiliary error on '
              'top of the pronoun issue.',
          reaction:
              '"Weren\'t they?" There is no "were" in that sentence. You are '
              'chasing ghosts.',
          coach: 'The verb is "switched off", so the tag repeats "did", not '
              '"were".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 4: Nervous - passive voice ---------------------------------
    InterrogationTurn(
      mood: SuspectMood.nervous,
      targetType: InterrogationTargetType.evidenceContradiction,
      targetClaim: 'The inner vault was opened with Mack\'s key from inside.',
      targetEvidence: 'Shared Blueprint',
      evidenceDecoys: ['Workshop Drill Bit', 'Burned Ledger'],
      contextNote:
          'His own neat hand maps the inner vault route on the blueprint. The '
          'passive hides the person, not the access.',
      suspectLine:
          'Fine. My key opened the outer door. But the inner vault was opened '
          'from the inside. That takes a code I do not have.',
      detectivePrompt: 'The inner vault was opened with your key, ____?',
      options: [
        TagOption(
          'wasn\'t it?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Passive "was opened" keeps "was" in the tag and pins the '
              'blueprint\'s inner-vault route to his key.',
          reaction:
              'I... the key was in my pocket all night. It must have been. '
              'Right?',
          coach:
              'Passive "was opened" -> the tag repeats "was" with the subject '
              '"it": wasn\'t it?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'was it?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'The auxiliary is right, but the same-polarity echo lets him '
              'explain instead of answering the contradiction.',
          reaction: 'Was it? You are asking me about my own key? Ask the door.',
          coach:
              'Same polarity is grammatical but sounds doubtful, so it presses '
              'less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t it?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Passive trap: "was opened" is not "did open". Dropping "be" '
              'abandons the evidence.',
          reaction:
              '"Didn\'t it?" The door *was opened*, not *did open*. Wrong '
              'helper.',
          coach: 'The passive uses "be" (was), so the tag cannot use "did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'weren\'t you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'The subject is the vault, not Mack. Swapping the pronoun points '
              'the charge at the wrong noun.',
          reaction:
              '"Weren\'t you?" The subject is the vault, not me. Your aim is '
              'slipping.',
          coach:
              'The statement is about "the inner vault" (it), not about you.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 5: Scared - modal "must have" + someone + motive -----------
    InterrogationTurn(
      mood: SuspectMood.scared,
      targetType: InterrogationTargetType.motive,
      targetClaim: 'Someone else copied the key and set Mack up.',
      targetEvidence: 'Burned Ledger',
      evidenceDecoys: ['Two Coffee Cups', 'Old Photograph'],
      contextNote:
          'The burned ledger is in his hand: "For the old days. For us." A '
          'framed man does not write that about nine hundred bars.',
      suspectLine:
          'Someone must have copied my key years ago. I am a victim here, not '
          'a thief.',
      detectivePrompt: 'Someone must have copied your key for you, ____?',
      options: [
        TagOption(
          'mustn\'t they?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              '"Must have" keeps "must" in the tag and "someone" takes "they" - '
              'and the ledger note destroys the victim story.',
          reaction:
              'They - no one copied it! I mean... I would have noticed. I would '
              'have!',
          coach:
              '"Must have" keeps "must" in the tag; "someone" is referred to '
              'as "they".',
          stance: SuspectStance.panicked,
          mood: SuspectMood.desperate,
        ),
        TagOption(
          'must they?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              'Grammatical echo: right modal, right pronoun, but it invites him '
              'to shrug off the ledger.',
          reaction: 'Must they? That is not even a challenge. That is a shrug.',
          coach:
              'Same polarity is grammatical but weak - it sounds like doubt.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t they?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              'Modal trap: you dropped "must" for "did", so the tag no longer '
              'matches the claim he is hiding behind.',
          reaction: '"Didn\'t they?" You dropped the modal. The sentence has '
              '"must".',
          coach: '"Must have" keeps "must" in the tag, not "did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'haven\'t they?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              'Wrong auxiliary: the modal "must" comes first, so "have" cannot '
              'lead the tag.',
          reaction:
              '"Haven\'t they?" The modal comes first, detective. You know '
              'this.',
          coach: 'The statement already has "must", so the tag repeats "must".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 6: Angry - imperative / request ----------------------------
    InterrogationTurn(
      mood: SuspectMood.angry,
      targetType: InterrogationTargetType.motive,
      targetClaim: 'Mack is stalling instead of answering about Vault A.',
      targetEvidence: 'Old Photograph',
      evidenceDecoys: ['Burned Ledger', 'Shared Blueprint'],
      contextNote:
          'He still carries the photo from when you were twelve. He is not '
          'cold about this - he is stalling.',
      suspectLine:
          'I am not answering another question about that vault. Put the file '
          'away, detective.',
      detectivePrompt: 'Put the report down and answer me, ____?',
      options: [
        TagOption(
          'will you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.imperativeRequest,
          contextReason:
              'An imperative takes "will you?" - and it corners the stall the '
              'photograph exposes.',
          reaction:
              'Fine. Fine! Ask your question. Just stop looking at me like '
              'that.',
          coach:
              'Imperatives take "will you?" (or "won\'t you?"); "will you?" is '
              'the hard demand that fits an interrogation.',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'won\'t you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.imperativeRequest,
          contextReason:
              'Grammatically valid after an imperative, but it sounds like an '
              'invitation - too soft to break the stall.',
          reaction: 'Won\'t I? You are asking nicely now? It will not work.',
          coach: 'Imperatives can take "won\'t you?", but it reads as an '
              'invitation rather than a command.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.imperativeRequest,
          contextReason:
              'The imperative trap: a "do" tag belongs to a do-verb statement, '
              'not to a command.',
          reaction:
              '"Don\'t you?" That is not even a command. That is a shrug with a '
              'question mark.',
          coach: 'An imperative does not take "don\'t you?"; use "will you?".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'are you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.imperativeRequest,
          contextReason:
              'No "be" in the imperative, so "are you?" is a broken auxiliary '
              'and loses the command.',
          reaction:
              '"Are you?" What is the question? You have lost the sentence, '
              'old friend.',
          coach:
              'There is no "be" in "Put the report down", so the tag cannot use '
              '"are".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 7: Desperate - negative adverb ("hardly") ------------------
    InterrogationTurn(
      mood: SuspectMood.desperate,
      targetType: InterrogationTargetType.logicalContradiction,
      targetClaim:
          'Only someone with Mack\'s exact skill could crack the vault.',
      targetEvidence: 'Workshop Drill Bit',
      evidenceDecoys: ['Shared Blueprint', 'Old Photograph'],
      contextNote:
          'Hardly anyone could do it - and the drill bit carries the serial of '
          'his own workshop. That is not modesty, it is a confession-shaped '
          'brag.',
      suspectLine:
          'Hardly anyone in this city could crack that vault. You think I am '
          'some kind of genius?',
      detectivePrompt: 'Hardly anyone could crack that vault, ____?',
      options: [
        TagOption(
          'could they?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.negativeAdverb,
          contextReason:
              '"Hardly" makes the statement negative, so the tag is positive; '
              '"anyone" takes "they" - and only his craft fits.',
          reaction: '...No. No, they could not. So why are you looking at me?',
          coach:
              '"Hardly" makes the statement negative, so the tag is positive; '
              '"anyone" takes "they".',
          stance: SuspectStance.panicked,
          mood: SuspectMood.desperate,
        ),
        TagOption(
          'isn\'t that right?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.negativeAdverb,
          contextReason:
              'A generic tag is grammatical, but it ignores "could" and turns '
              'the skill claim into small talk.',
          reaction: 'Right? You are asking me to agree with my own trap now.',
          coach:
              'Valid tag question, but it drops the modal "could" and weakens '
              'the charge.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'couldn\'t they?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.negativeAdverb,
          contextReason:
              'The negative-adverb trap: "hardly" is already negative, so a '
              'negative tag flips the meaning.',
          reaction:
              'Couldn\'t they? You are arguing with your own sentence now.',
          coach: '"Hardly" is already negative, so a negative tag breaks the '
              'polarity.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'did they?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.negativeAdverb,
          contextReason:
              'Wrong auxiliary: the claim uses "could", so the tag must repeat '
              '"could", not "did".',
          reaction:
              '"Did they?" Could they or did they? Pick one and finish it.',
          coach: 'The statement uses "could", so the tag repeats "could".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 8: Desperate - present perfect continuous ------------------
    InterrogationTurn(
      mood: SuspectMood.desperate,
      targetType: InterrogationTargetType.logicalContradiction,
      targetClaim: 'Mack spent a full year planning the Reserve job.',
      targetEvidence: 'Burned Ledger',
      evidenceDecoys: ['Shared Blueprint', 'Two Coffee Cups'],
      contextNote:
          'The ledger lists every bar and a note to "us". A year of planning, '
          'not a moment of impulse.',
      suspectLine:
          'We were brothers once. You really think I spent a whole year digging '
          'under that vault just to hurt you?',
      detectivePrompt: 'You have been planning this for a year, ____?',
      options: [
        TagOption(
          'haven\'t you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Present perfect continuous "have been planning" keeps "have" in '
              'the tag, and the ledger dates the whole year.',
          reaction:
              '...A year. Yes. Every night, with your old photo on the wall. '
              'Every single night.',
          coach: 'Present perfect continuous "have been planning" -> the tag '
              'repeats "have": haven\'t you?',
          stance: SuspectStance.confessed,
          mood: SuspectMood.desperate,
        ),
        TagOption(
          'have you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'The auxiliary is right, but the doubtful echo gives him room to '
              'play the wounded brother.',
          reaction:
              'Have I? You always did ask the wrong question at the right '
              'moment.',
          coach: 'Same polarity is grammatical but sounds like doubt, so it '
              'presses less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Tense trap: the planning is still unfolding in the perfect, so '
              '"did" drags the claim into the past.',
          reaction:
              '"Didn\'t you?" I *have been* planning. That is still going on, '
              'detective.',
          coach: '"Have been planning" is present perfect continuous -> repeat '
              '"have", not "did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'weren\'t you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Planning is not being: "were" is the wrong auxiliary for the '
              'whole claim.',
          reaction:
              '"Weren\'t you?" Planning is not being. You have forgotten your '
              'own rules.',
          coach: 'The statement uses "have been", so the tag must use "have".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
  ],
  mistakeTurns: {
    // ---- After a Turn 1 slip: he laughs - access denial -------------------
    1: InterrogationTurn(
      mood: SuspectMood.laughing,
      targetType: InterrogationTargetType.accessDenial,
      targetClaim: 'Mack knows the Reserve\'s guard rotation by heart.',
      targetEvidence: 'Two Coffee Cups',
      contextNote:
          'The guard\'s cup in his back room is why he knows the rotation.',
      suspectLine:
          'Ha! You cannot even keep your tenses straight. This is going to be '
          'easy.',
      detectivePrompt: 'You know the Reserve\'s guard rotation by heart, ____?',
      options: [
        TagOption(
          'don\'t you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Present simple "know" takes "do"; the guard\'s cup explains how '
              'he knows the rotation.',
          reaction: 'Everyone in the business knows it. That is not evidence.',
          coach:
              'Present simple "know" -> helper "do". Positive -> don\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'do you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Grammatical echo: it asks him to confirm instead of tying him to '
              'the guard.',
          reaction: 'Do I? You tell me, old friend.',
          coach: 'Same polarity is grammatical but sounds doubtful.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'aren\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Verb trap: "know" is not "be", so an "are" tag misses the claim.',
          reaction: '"Aren\'t you?" Knowing is not being. Wrong verb.',
          coach: 'Use "do" for the verb "know", not "are".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'didn\'t he?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.indefiniteSubject,
          contextReason:
              'Pronoun and tense both break: the subject is "you", and the '
              'claim is present.',
          reaction:
              '"Didn\'t he?" Now there is a "he"? You are inventing people.',
          coach: 'The subject is "you", so the tag must be "you".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 2 slip: he laughs - accomplice ---------------------
    2: InterrogationTurn(
      mood: SuspectMood.laughing,
      targetType: InterrogationTargetType.logicalContradiction,
      targetClaim: 'Mack had an accomplice on the night of the job.',
      targetEvidence: 'Two Coffee Cups',
      contextNote:
          'Two cups, two sets of prints. "Alone" is the claim the evidence '
          'already broke.',
      suspectLine: 'Still guessing, detective? I thought you knew me better.',
      detectivePrompt: 'You didn\'t work alone that night, ____?',
      options: [
        TagOption(
          'did you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Negative "didn\'t" takes a positive tag; the two cups already '
              'answer whether he worked alone.',
          reaction: 'I - of course I worked alone. I always work alone.',
          coach: 'Negative "didn\'t" -> positive tag: did you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Grammatical echo with the wrong polarity for a challenge: it '
              'sounds like a stutter, not an accusation.',
          reaction: 'Same polarity? That is not a question, that is a stutter.',
          coach: 'Repeating the negative tag sounds doubtful, not accusing.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Tense trap: "didn\'t work" is past, so a present tag slides away '
              'from the night in question.',
          reaction:
              '"Don\'t you?" Present tense. You keep missing the timeline.',
          coach: '"Didn\'t" is past; "don\'t" is present.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'were you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason: 'Wrong auxiliary: "work" takes "did", never "were".',
          reaction: '"Were you?" There is no "were" in that sentence.',
          coach: 'Repeat the helper "did", not "were".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 3 slip: he laughs - second tunnel ------------------
    3: InterrogationTurn(
      mood: SuspectMood.laughing,
      targetType: InterrogationTargetType.evidenceContradiction,
      targetClaim: 'A second tunnel runs under the vault.',
      targetEvidence: 'Shared Blueprint',
      contextNote:
          'The blueprint shows two lines, not one. His hand drew both.',
      suspectLine:
          'Heh. My old friend, fumbling in front of me. Go on, entertain me.',
      detectivePrompt: 'There is a second tunnel under the vault, ____?',
      options: [
        TagOption(
          'isn\'t there?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              '"There is" takes "isn\'t there?", and the blueprint already '
              'shows the second line.',
          reaction: 'A second tunnel? I - who told you about a second tunnel?',
          coach: '"There is" -> negative tag "isn\'t there?".',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'is there?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Grammatical echo: it invites him to deny the tunnel the '
              'blueprint already proves.',
          reaction: 'Is there? Then go and find it.',
          coach: 'Same polarity is grammatical but weak.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'isn\'t it?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason: 'Existential trap: "there" is the subject, not "it".',
          reaction: '"Isn\'t it?" The word is "there", not "it".',
          coach: 'Keep "there" in the tag: "isn\'t there".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'aren\'t there?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Number error: "there is" is singular, so "aren\'t" breaks the '
              'auxiliary.',
          reaction: '"Aren\'t there?" One tunnel. One. Singular.',
          coach: '"There is" is singular, so use "isn\'t there".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 4 slip: he laughs - alarm time ---------------------
    4: InterrogationTurn(
      mood: SuspectMood.laughing,
      targetType: InterrogationTargetType.timeAlibi,
      targetClaim: 'The alarm was cut before midnight.',
      targetEvidence: 'Burned Ledger',
      contextNote:
          'The burned ledger timestamps the job before midnight. His timeline '
          'collapses there.',
      suspectLine: 'You are embarrassing yourself. Even the rookies ask better '
          'questions.',
      detectivePrompt: 'The alarm was switched off before midnight, ____?',
      options: [
        TagOption(
          'wasn\'t it?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Passive "was switched off" keeps "was", and the ledger puts the '
              'cut before midnight.',
          reaction: 'The alarm? I... the alarm is not my department.',
          coach: 'Passive "was switched off" -> wasn\'t it?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'was it?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Grammatical echo: right auxiliary, but it lets him point at the '
              'guard instead of the timeline.',
          reaction: 'Was it? Ask the guard who was asleep at his desk.',
          coach: 'Same polarity is grammatical but sounds like a guess.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t it?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Passive trap: "was switched off" cannot take a "did" tag.',
          reaction: '"Didn\'t it?" The alarm *was switched off*. Use "was".',
          coach: 'The passive keeps "be": was / wasn\'t.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'weren\'t they?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'The alarm is one thing, so "they" and "weren\'t" are both wrong.',
          reaction: '"Weren\'t they?" The alarm is one thing, not a crowd.',
          coach: 'The subject is "the alarm" (it), so use "wasn\'t it".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 5 slip: he laughs - help inside --------------------
    5: InterrogationTurn(
      mood: SuspectMood.laughing,
      targetType: InterrogationTargetType.accessDenial,
      targetClaim: 'Mack had help from inside the Reserve.',
      targetEvidence: 'Two Coffee Cups',
      contextNote: 'The guard\'s cup says the help had a name and a shift.',
      suspectLine: 'Keep going. I have all night, and you have nothing.',
      detectivePrompt: 'You must have had help inside the Reserve, ____?',
      options: [
        TagOption(
          'mustn\'t you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              '"Must have" keeps "must" in the tag and presses the guard link '
              'the cups expose.',
          reaction: 'Help? I - no one helped me. No one had to.',
          coach: '"Must have" keeps "must" in the tag; the subject is "you".',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'must you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Grammatical echo: it sounds like a complaint, not a charge about '
              'inside help.',
          reaction: 'Must I? You sound like my mother now.',
          coach: 'Same polarity is grammatical but presses less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Modal trap: dropping "must" for "did" abandons the claim.',
          reaction: '"Didn\'t you?" You dropped the modal again.',
          coach: 'The statement has "must", so repeat "must".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'haven\'t you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Wrong auxiliary: "must" leads, so "have" cannot take the tag.',
          reaction: '"Haven\'t you?" Must, detective. The word is must.',
          coach: 'Repeat the modal "must", not "have".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 6 slip: he laughs - night shift --------------------
    6: InterrogationTurn(
      mood: SuspectMood.laughing,
      targetType: InterrogationTargetType.accessDenial,
      targetClaim: 'Mack once worked the night shift inside the Reserve.',
      targetEvidence: 'Old Photograph',
      contextNote:
          'The old photo shows how long he has known that building - and who '
          'would have given him a shift.',
      suspectLine:
          'Ha! You used to be the best in the precinct. What happened to you?',
      detectivePrompt: 'You used to work the night shift at the Reserve, ____?',
      options: [
        TagOption(
          'didn\'t you?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              '"Used to" is a past habit, so "didn\'t" is the tag; the photo '
              'places him at that building long before the bar.',
          reaction:
              'Years ago. Before the bar. That does not mean anything now.',
          coach: '"Used to" -> past habit -> tag with "didn\'t".',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'did you?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Grammatical echo: it sounds like nostalgia, not a challenge to '
              'his old access.',
          reaction: 'Did I? You were there too, remember?',
          coach: 'Same polarity is grammatical but sounds doubtful.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Tense trap: "used to" is past, so a present tag leaves the claim '
              'behind.',
          reaction: '"Don\'t you?" "Used to" is past. Stay in the past.',
          coach: '"Used to" takes "didn\'t", not "don\'t".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'weren\'t you?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Wrong auxiliary: the verb is "work", so "were" cannot carry the '
              'tag.',
          reaction: '"Weren\'t you?" Work is not being. Wrong verb.',
          coach: 'The verb is "work", so use "did" in the tag.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 7 slip: he laughs - nobody else --------------------
    7: InterrogationTurn(
      mood: SuspectMood.laughing,
      targetType: InterrogationTargetType.logicalContradiction,
      targetClaim: 'Only Mack could have built that tunnel.',
      targetEvidence: 'Workshop Drill Bit',
      contextNote:
          'The drill bit serial comes from his workshop alone. "Nobody else" is '
          'the claim, and the bit answers it.',
      suspectLine: 'One more mistake and I walk out of here, old friend.',
      detectivePrompt: 'Nobody else could have built that tunnel, ____?',
      options: [
        TagOption(
          'could they?',
          TagGrade.optimal,
          evaluation: TagEvaluationStatus.caseOptimal,
          trickyPattern: TrickyPatternType.negativeAdverb,
          contextReason:
              '"Nobody" is negative, so the tag is positive; "nobody" takes '
              '"they" - and the drill bit is his alone.',
          reaction:
              'No. No one else. I - I mean, how would I know who built it?',
          coach: '"Nobody" is negative -> positive tag; "nobody" takes "they".',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'isn\'t that right?',
          TagGrade.partial,
          evaluation: TagEvaluationStatus.grammarValidOnly,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'A generic tag is grammatical but drops "could" and turns the '
              'skill claim into small talk.',
          reaction: 'Right? You want me to agree with that?',
          coach: 'Valid tag, but it ignores the modal "could".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'couldn\'t they?',
          TagGrade.offTopic,
          evaluation: TagEvaluationStatus.trickyTrapFail,
          trickyPattern: TrickyPatternType.negativeAdverb,
          contextReason:
              'Negative trap: "nobody" already makes the statement negative, so '
              'a negative tag flips the meaning.',
          reaction: 'Couldn\'t they? You are doubting your own witness.',
          coach: '"Nobody" is already negative, so the tag must be positive.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'did they?',
          TagGrade.wrong,
          evaluation: TagEvaluationStatus.polarityOrAuxErr,
          trickyPattern: TrickyPatternType.standardAux,
          contextReason:
              'Wrong auxiliary: the claim uses "could", so "did" cannot carry '
              'the tag.',
          reaction: '"Did they?" Could they or did they? Choose one.',
          coach: 'The statement uses "could", so repeat "could".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
  },
);
