import '../models/case_models.dart';

/// Case 01 - five turns on the main path, plus a smug alternate question for
/// each turn that follows a slip.
///
/// Win: pressure 100. Lose: HP 0 or out of questions.
/// Pressure: Optimal +40 (x2 with Intimidate), Partial +20,
/// Off-Topic -5, Wrong -10. Confession at 100.
const CaseData case01 = CaseData(
  code: 'CASE 01',
  title: 'The Back-Alley Vault Job',
  briefing:
      'Last night, someone broke into Vault 7 through the back alley and '
      'walked away with \$5,000 in cash. A masked man was seen near the '
      'scene. Make him confess - using the right Tag Questions.',
  alibi: '"I was home all night, watching reruns. I never went near that '
      'vault."',
  evidence: [
    Evidence(
      title: 'CCTV Still',
      description:
          'A masked figure at the vault\'s back door. Timestamp: 11:52 PM.',
    ),
    Evidence(
      title: 'Torn Blue Fabric',
      description:
          'Blue wool fibers caught on the vault latch - they match a jacket.',
    ),
    Evidence(
      title: 'Bank Paper Strip',
      description:
          'A strip marked "VAULT 7 - \$5,000" found in the suspect\'s bag.',
    ),
    Evidence(
      title: 'Alley Footprints',
      description:
          'Muddy boot prints behind the vault match the worn tread of the '
          'suspect\'s work boots.',
      unlockTurn: 1,
    ),
    Evidence(
      title: 'Apartment Cash Wrapper',
      description:
          'A bank wrapper stamped "VAULT 7 - \$5,000" was found in the '
          'suspect\'s apartment trash.',
      unlockTurn: 2,
    ),
  ],
  confession:
      '...All right! I did it! I took the cash from the Back-Alley Vault. '
      'Just... take me in, detective.',
  rules: [
    'Positive statement -> negative tag (were -> weren\'t you?).',
    'Negative statement -> positive tag (didn\'t -> did you?).',
    'Repeat the same helper verb. No helper verb? Use do / does / did.',
    'The tag pronoun must match the subject (You -> you).',
    'Same-polarity tags are grammatical but sound doubtful - weak pressure.',
  ],
  turns: [
    // ---- Turn 1: Smug ----------------------------------------------------
    InterrogationTurn(
      mood: SuspectMood.smug,
      targetType: InterrogationTargetType.timeAlibi,
      targetClaim: 'He was inside the Back-Alley Vault at midnight.',
      targetEvidence: 'CCTV Still',
      evidenceDecoys: ['Torn Blue Fabric', 'Bank Paper Strip'],
      evidenceNote:
          'The camera timestamp puts him at the vault\'s back door at 11:52 PM.',
      contextNote:
          'His alibi is "home all night". The camera timestamp is what breaks it.',
      suspectLine:
          'Midnight? Please. I was home all night, detective. '
          'You\'ve got nothing on me.',
      detectivePrompt: 'You were at the Back-Alley Vault at midnight, ____?',
      options: [
        TagOption(
          'weren\'t you?',
          TagGrade.optimal,
          reaction:
              'W-what? That camera footage is grainy. It could be anybody!',
          coach:
              'Positive statement + "were" -> negative tag with the same verb: weren\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'were you?',
          TagGrade.partial,
          reaction:
              'Ha! "Were you?" You sound like you\'re guessing. Ask me properly.',
          coach:
              'Same-polarity tags are grammatical, but they sound doubtful and press less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'aren\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Aren\'t you?" Right now? We\'re talking about last night, pal.',
          coach:
              '"Aren\'t" is present tense. The statement is past, so use weren\'t.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'wasn\'t he?',
          TagGrade.wrong,
          reaction:
              '"Wasn\'t he"? Who\'s "he"? You\'re mixing me up with someone else.',
          coach:
              'The tag pronoun must match the subject: "You" -> "you", not "he".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 2: Nervous -------------------------------------------------
    InterrogationTurn(
      mood: SuspectMood.nervous,
      targetType: InterrogationTargetType.evidenceContradiction,
      targetClaim: 'He wore the blue jacket to the vault that night.',
      targetEvidence: 'Torn Blue Fabric',
      evidenceDecoys: ['CCTV Still', 'Alley Footprints'],
      evidenceNote:
          'The torn jacket fiber matches the wool caught on the vault latch.',
      contextNote:
          'Anyone can own a blue jacket. The torn fiber is what ties his jacket '
          'to the latch.',
      suspectLine:
          'Fine, maybe I walked past the alley. Lots of people do. '
          'That doesn\'t prove anything.',
      detectivePrompt: 'You wore a blue jacket that night, ____?',
      options: [
        TagOption(
          'didn\'t you?',
          TagGrade.optimal,
          reaction:
              'Th-that jacket... Everybody owns a blue jacket! It\'s a popular color!',
          coach:
              '"Wore" is past simple -> helper verb "did". Positive statement -> didn\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'did you?',
          TagGrade.partial,
          reaction:
              'Did I? Maybe, maybe not. You\'re fishing, detective.',
          coach:
              'Did you? is grammatical but sounds unsure. Opposite polarity hits harder.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Don\'t you?" Present tense? Get your timeline straight.',
          coach:
              '"Don\'t" is present simple. "Wore" is past, so you need didn\'t.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'weren\'t you?',
          TagGrade.wrong,
          reaction:
              '"Weren\'t you"? That doesn\'t even fit the question. Pathetic.',
          coach:
              'Verbs other than "be" take do / does / did in the tag, never "were".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 3: Cornered ------------------------------------------------
    InterrogationTurn(
      mood: SuspectMood.nervous,
      targetType: InterrogationTargetType.evidenceContradiction,
      targetClaim: 'He carried the stolen cash out in his bag.',
      targetEvidence: 'Bank Paper Strip',
      evidenceDecoys: ['Apartment Cash Wrapper', 'CCTV Still'],
      evidenceNote:
          'The Vault 7 bank strip was hidden in his own bag, not just near him.',
      contextNote:
          'The apartment wrapper is suspicious, but the strip in his bag is '
          'what proves he carried the cash out.',
      suspectLine:
          'S-stop it! You can\'t prove I touched that vault! '
          'I... I wore gloves, okay?!',
      detectivePrompt: 'You\'ve hidden the stolen cash in your bag, ____?',
      options: [
        TagOption(
          'haven\'t you?',
          TagGrade.optimal,
          reaction: 'N-no! Not the bag! Please, don\'t look in the bag!',
          coach:
              '"You\'ve" = you have, so the tag repeats the helper: haven\'t you?',
          stance: SuspectStance.panicked,
          mood: SuspectMood.scared,
        ),
        TagOption(
          'have you?',
          TagGrade.partial,
          reaction:
              'Have I? Ha... ha... You\'re bluffing. Right? You\'re bluffing.',
          coach:
              '"Have you?" is grammatical, but it sounds like a doubt, not a charge.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Didn\'t you"? That was about the jacket. You\'re out of order!',
          coach:
              '"Didn\'t" belongs to past simple. "You\'ve hidden" is present perfect.',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'isn\'t it?',
          TagGrade.wrong,
          reaction: '"Isn\'t it"? What is "it"?! Make sense, detective!',
          coach:
              'Match the subject and verb: "You\'ve" -> haven\'t you, not "isn\'t it".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 4: Angry ---------------------------------------------------
    InterrogationTurn(
      mood: SuspectMood.angry,
      targetType: InterrogationTargetType.locationAlibi,
      targetClaim: 'He walked through the back alley on foot.',
      targetEvidence: 'Alley Footprints',
      evidenceDecoys: ['Torn Blue Fabric', 'Bank Paper Strip'],
      evidenceNote:
          'The boot prints behind the vault match the worn tread of his boots.',
      contextNote:
          'The fiber proves his jacket was there. The boot prints prove he '
          'walked there himself.',
      suspectLine:
          'Those blue fibers? Half this city wears blue. You\'re chasing ghosts.',
      detectivePrompt: 'You can explain the fibers on the vault latch, ____?',
      options: [
        TagOption(
          'can\'t you?',
          TagGrade.optimal,
          reaction:
              'I-I can explain! I mean... I don\'t have to explain anything to you!',
          coach:
              'Modal "can" repeats in the tag. Positive -> negative: can\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.scared,
        ),
        TagOption(
          'can you?',
          TagGrade.partial,
          reaction: 'Can I? Sure. Maybe. Ask something that matters.',
          coach:
              '"Can you?" is grammatical, but the same polarity sounds like doubt.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Don\'t you?" I *can*, not *do*. Different verb, detective.',
          coach:
              'The statement already has "can", so the tag must repeat "can", not "do".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'couldn\'t you?',
          TagGrade.wrong,
          reaction:
              '"Couldn\'t you?" Couldn\'t what? Finish your sentence properly.',
          coach:
              'Keep the same modal: "can" -> can\'t, not "couldn\'t".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 5: Desperate -----------------------------------------------
    InterrogationTurn(
      mood: SuspectMood.desperate,
      targetType: InterrogationTargetType.locationAlibi,
      targetClaim: 'The stolen \$5,000 is still in his apartment.',
      targetEvidence: 'Apartment Cash Wrapper',
      evidenceDecoys: ['Bank Paper Strip', 'CCTV Still'],
      evidenceNote:
          'The Vault 7 cash wrapper was in his apartment trash, not at the vault.',
      contextNote:
          'The strip proves he handled the cash. The wrapper in his trash puts '
          'the money inside his apartment.',
      suspectLine: 'You have nothing! Nothing but words and a grainy photo!',
      detectivePrompt: 'The \$5,000 is still in your apartment, ____?',
      options: [
        TagOption(
          'isn\'t it?',
          TagGrade.optimal,
          reaction: '...Please. I have a family. Please don\'t open that door.',
          coach:
              '"The \$5,000" is singular "it" -> positive statement, negative tag: isn\'t it?',
          stance: SuspectStance.panicked,
          mood: SuspectMood.desperate,
        ),
        TagOption(
          'is it?',
          TagGrade.partial,
          reaction:
              'Is it? Maybe. Maybe not. You\'ll never get a warrant in time.',
          coach:
              '"Is it?" is grammatical, but it sounds like you are asking, not accusing.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'aren\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Aren\'t you?" You\'re asking about me, not the money.',
          coach:
              'The subject is "the \$5,000" (it), not "you". Match the subject.',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'doesn\'t it?',
          TagGrade.wrong,
          reaction:
              '"Doesn\'t it?" It\'s *is*, not *does*. You\'re falling apart.',
          coach:
              'With the verb "be" the tag uses "is/isn\'t", never "does/doesn\'t".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
  ],
  mistakeTurns: {
    // ---- After a Turn 1 slip: the thief grins ---------------------------
    1: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine:
          'See? You can\'t even ask a straight question. '
          'Maybe I should just go home.',
      detectivePrompt: 'You were home alone all evening, ____?',
      options: [
        TagOption(
          'weren\'t you?',
          TagGrade.optimal,
          reaction: '...Alone? Yes. Alone. Why does it matter?',
          coach:
              'Positive past "were" -> negative tag: weren\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'were you?',
          TagGrade.partial,
          reaction: '"Were you?" You\'re already lost, detective.',
          coach:
              'Same polarity is grammatical but weak - it sounds like a guess.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'aren\'t you?',
          TagGrade.offTopic,
          reaction:
              'Present tense again? Tonight I\'m here. Last night is gone.',
          coach: '"Aren\'t" is present; the statement is past.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'didn\'t he?',
          TagGrade.wrong,
          reaction: '"Didn\'t he?" Now there\'s a "he"? You\'re inventing people.',
          coach: 'The subject is "you", so the tag must be "you".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 2 slip: the thief grins ---------------------------
    2: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine: 'Ha! You already slipped. This is almost too easy.',
      detectivePrompt: 'You didn\'t leave the house that night, ____?',
      options: [
        TagOption(
          'did you?',
          TagGrade.optimal,
          reaction: 'I... of course I didn\'t. Why are you looking at me like that?',
          coach:
              'Negative statement -> positive tag: didn\'t -> did you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.partial,
          reaction:
              'Same polarity? That\'s not a challenge, detective. That\'s a guess.',
          coach:
              'Repeating the negative tag sounds doubtful, not accusing.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          reaction: '"Don\'t you?" Present tense. You keep forgetting the timeline.',
          coach: '"Didn\'t" is past; "don\'t" is present. Match the tense.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'were you?',
          TagGrade.wrong,
          reaction: '"Were you?" There\'s no "were" in that sentence. Try again.',
          coach: 'Repeat the helper: "didn\'t" -> "did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 3 slip: the thief grins ---------------------------
    3: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine: 'Heh. Still fumbling? Go on, entertain me.',
      detectivePrompt: 'You weren\'t near the back alley at all, ____?',
      options: [
        TagOption(
          'were you?',
          TagGrade.optimal,
          reaction: 'N-no. I wasn\'t. I mean... why would I be?',
          coach:
              'Negative statement with "were" -> positive tag: were you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'weren\'t you?',
          TagGrade.partial,
          reaction: '"Weren\'t you?" You already said I wasn\'t. Pick a side.',
          coach:
              'Same polarity sounds like doubt - it drains less pressure.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          reaction: '"Didn\'t you?" Wrong verb, wrong tense. Keep up.',
          coach: 'The statement uses "were", so the tag repeats "were".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'aren\'t you?',
          TagGrade.wrong,
          reaction: '"Aren\'t you?" That\'s now, not last night.',
          coach: '"Aren\'t" is present; the statement is past.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 4 slip: the thief grins ---------------------------
    4: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine: 'Last chance, detective. And you\'re still asking wrong.',
      detectivePrompt: 'You don\'t know anything about the vault code, ____?',
      options: [
        TagOption(
          'do you?',
          TagGrade.optimal,
          reaction: 'I... no. No, I don\'t. Why are you smiling?',
          coach:
              'Negative present "don\'t" -> positive tag: do you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.partial,
          reaction: '"Don\'t you?" That\'s the same idea twice. Weak.',
          coach: 'Same polarity is grammatical but presses less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Didn\'t you?" Past tense again? We\'re talking right now.',
          coach: '"Don\'t" is present; "didn\'t" is past.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'are you?',
          TagGrade.wrong,
          reaction: '"Are you?" Are you what? You dropped the verb.',
          coach: 'Repeat the helper "do", not "are".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
  },
);
