import '../models/case_models.dart';

/// Case 02 - "The Crooked Badge".
///
/// A harder case: six turns instead of five, a higher confession threshold
/// (160), and trickier tag questions (negative statements, "there is/are",
/// modals, "nobody", and past continuous). The suspect is a corrupt detective
/// interrogated in the precinct office, with his own expression set.
///
/// Win: pressure 160. Lose: HP 0 or out of questions.
/// Pressure: Optimal +40 (x2 with Intimidate), Partial +20,
/// Off-Topic -5, Wrong -10.
const CaseData case02 = CaseData(
  code: 'CASE 02',
  title: 'The Crooked Badge',
  backgroundAsset: 'background/level 2.png',
  // The Level 2 opening cutscene, placed in assets/video/.
  cutsceneAsset: 'assets/video/Case02_Heist_Busted_no_voice.mp4',
  confessThreshold: 160,
  spriteAssets: {
    SuspectStance.calm: 'characters/Crayon Noir Detective Sticker.png',
    SuspectStance.hesitant: 'characters/Detektif Cemas dengan Tanda Tanya.png',
    SuspectStance.panicked: 'characters/Detektif Panik dengan Fedora.png',
    SuspectStance.laughing: 'characters/Tawa Jahat Detektif Berjas Biru.png',
    SuspectStance.confessed: 'characters/Stiker Detektif Kalah dan Lelah.png',
  },
  portraitAssets: {
    SuspectStance.calm:
        'assets/images/characters/Crayon Noir Detective Sticker.png',
    SuspectStance.hesitant:
        'assets/images/characters/Detektif Cemas dengan Tanda Tanya.png',
    SuspectStance.panicked:
        'assets/images/characters/Detektif Panik dengan Fedora.png',
    SuspectStance.laughing:
        'assets/images/characters/Tawa Jahat Detektif Berjas Biru.png',
    SuspectStance.confessed:
        'assets/images/characters/Stiker Detektif Kalah dan Lelah.png',
  },
  briefing:
      'Fifty thousand dollars has vanished from the precinct evidence locker. '
      'Only one detective had the key and the code - the man sitting across '
      'from you. Make him confess, using the right Tag Questions.',
  alibi: '"I logged that cash in at six and went straight home. If something '
      'is missing, that is not my problem."',
  evidence: [
    Evidence(
      title: 'Forged Log Entry',
      description: 'Your signature is on the locker log - signed twice, in two '
          'different pens.',
    ),
    Evidence(
      title: 'Empty Evidence Bag',
      description:
          'The bag marked "VAULT EVIDENCE - \$50,000" was found empty behind '
          'your desk.',
    ),
    Evidence(
      title: 'Keycard Swipe',
      description:
          'Your keycard opened the evidence locker at 11:40 PM - an hour '
          'after you said you went home.',
      unlockTurn: 1,
    ),
    Evidence(
      title: 'Deposit Slip',
      description:
          'A \$48,000 deposit was made the next morning under a false name.',
      unlockTurn: 3,
    ),
    Evidence(
      title: 'Blank Report Form',
      description:
          'The incident report for the missing cash is still blank - no '
          'signature, no time filed.',
    ),
    Evidence(
      title: 'Corridor Camera Feed',
      description:
          'The corridor camera feed was wiped for exactly the eleven minutes '
          'around the theft.',
      unlockTurn: 2,
    ),
    Evidence(
      title: 'Borrowed Keycard',
      description:
          'A junior detective\'s keycard was reported missing the same night - '
          'it was found in your desk drawer.',
      unlockTurn: 4,
    ),
  ],
  confession:
      '...All right! It was me. I took the fifty thousand from the evidence '
      'locker. I was going to run - I had the ticket booked. Just... cuff me, '
      'detective.',
  rules: [
    'Positive statement -> negative tag; negative statement -> positive tag.',
    'Repeat the same auxiliary or modal: be, have, do, can, should, could.',
    '"There is / there are" take "isn\'t there / aren\'t there".',
    'Negative words (nobody, nothing, never) take a positive tag.',
    '"Everyone / somebody / nobody" take "they"; "nothing" takes "it".',
    'Match the tense: past continuous -> wasn\'t / weren\'t.',
  ],
  turns: [
    // ---- Turn 1: Smug (past simple warm-up) ------------------------------
    InterrogationTurn(
      mood: SuspectMood.smug,
      targetType: InterrogationTargetType.evidenceContradiction,
      targetClaim: 'He signed the evidence log twice, in two different pens.',
      targetEvidence: 'Forged Log Entry',
      evidenceDecoys: ['Blank Report Form', 'Empty Evidence Bag'],
      evidenceNote:
          'Two signatures in two pens turn a clean log entry into a forgery.',
      contextNote:
          'A single signature means nothing. A second one, in a different pen, '
          'is the forgery that hid the missing cash.',
      suspectLine:
          'Fifty grand? Don\'t look at me. I logged that cash in and went '
          'home like a good little detective.',
      detectivePrompt: 'You signed the evidence log at six o\'clock, ____?',
      options: [
        TagOption(
          'didn\'t you?',
          TagGrade.optimal,
          reaction: 'Signed it? Sure, I signed it. That proves I did my job.',
          coach:
              'Past simple "signed" -> helper "did". Positive statement -> didn\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'did you?',
          TagGrade.partial,
          reaction:
              'Did I? Of course I did. Why are you asking things you already know?',
          coach:
              'Same-polarity tags are grammatical but sound doubtful, so they press less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Don\'t you?" That\'s present tense, pal. We are talking about six o\'clock last night.',
          coach:
              '"Don\'t" is present simple; "signed" is past, so use didn\'t.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'wasn\'t he?',
          TagGrade.wrong,
          reaction: '"Wasn\'t he?" Who is "he"? You are losing it, detective.',
          coach:
              'The tag pronoun must match the subject: "You" -> "you", not "he".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 2: Nervous (negative present perfect) ----------------------
    InterrogationTurn(
      mood: SuspectMood.nervous,
      targetType: InterrogationTargetType.evidenceContradiction,
      targetClaim: 'The \$50,000 evidence bag was emptied before it was filed.',
      targetEvidence: 'Empty Evidence Bag',
      evidenceDecoys: ['Forged Log Entry', 'Keycard Swipe'],
      evidenceNote:
          'The marked bag was found empty behind his desk, not in the locker.',
      contextNote:
          'The log says the cash went in. The empty bag behind his desk shows '
          'where it came out.',
      suspectLine:
          'So the bag is light. So what? Paperwork gets messy. That is not a '
          'crime.',
      detectivePrompt: 'You haven\'t logged the missing cash, ____?',
      options: [
        TagOption(
          'have you?',
          TagGrade.optimal,
          reaction: 'N-no, I... I was going to log it. I just got busy.',
          coach: 'Negative "haven\'t" -> positive tag: have you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'haven\'t you?',
          TagGrade.partial,
          reaction:
              'Haven\'t I? You already know the answer. Stop playing games.',
          coach:
              'Same polarity is grammatical but sounds like doubt, not an accusation.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Didn\'t you?" That is past simple. My sentence is present perfect.',
          coach:
              '"You haven\'t logged" is present perfect -> repeat "have", not "did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'isn\'t it?',
          TagGrade.wrong,
          reaction: '"Isn\'t it?" What is "it"? I am right here, detective.',
          coach:
              'The subject is "you", so the tag must use "you" and the helper "have".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 3: Angry ("there is") --------------------------------------
    InterrogationTurn(
      mood: SuspectMood.angry,
      targetType: InterrogationTargetType.timeAlibi,
      targetClaim: 'His keycard opened the locker at 11:40 PM.',
      targetEvidence: 'Keycard Swipe',
      evidenceDecoys: ['Corridor Camera Feed', 'Forged Log Entry'],
      evidenceNote:
          'The swipe time puts him back in the locker room after he went home.',
      contextNote:
          'The wiped feed hides the room. The swipe on his own keycard names '
          'the time.',
      suspectLine:
          'You are wasting time. There is no proof I ever touched that locker.',
      detectivePrompt: 'There is fifty thousand dollars missing, ____?',
      options: [
        TagOption(
          'isn\'t there?',
          TagGrade.optimal,
          reaction: 'I... yes. Missing. But that has nothing to do with me!',
          coach: '"There is" -> negative tag "isn\'t there?" (keep "there").',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'is there?',
          TagGrade.partial,
          reaction:
              'Is there? Funny how you only noticed when I am in the room.',
          coach:
              'Same polarity is grammatical but weak - it sounds like a question, not a charge.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'isn\'t it?',
          TagGrade.offTopic,
          reaction:
              '"Isn\'t it?" It is not "it" - it is a whole locker full of nothing!',
          coach: '"There is" takes "isn\'t there", not "isn\'t it".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'aren\'t there?',
          TagGrade.wrong,
          reaction:
              '"Aren\'t there?" Fifty grand is one amount. Singular, detective.',
          coach:
              '"Fifty thousand dollars" is treated as singular here -> "isn\'t there".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 4: Nervous (modal "should have") ---------------------------
    InterrogationTurn(
      mood: SuspectMood.nervous,
      targetType: InterrogationTargetType.logicalContradiction,
      targetClaim: 'He never filed a report on the missing cash.',
      targetEvidence: 'Blank Report Form',
      evidenceDecoys: ['Forged Log Entry', 'Deposit Slip'],
      evidenceNote:
          'A blank incident report means the loss was never officially opened.',
      contextNote:
          'No report, no alarm. The blank form is the silence around the theft.',
      suspectLine:
          'Okay, okay. Maybe I forgot a step. People forget things. It happens.',
      detectivePrompt:
          'You should have reported the missing cash at once, ____?',
      options: [
        TagOption(
          'shouldn\'t you?',
          TagGrade.optimal,
          reaction:
              'I should have. I know I should have. But I didn\'t, all right?',
          coach: 'Modals repeat: "should have" -> "shouldn\'t you?".',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.scared,
        ),
        TagOption(
          'should you?',
          TagGrade.partial,
          reaction: 'Should I? You tell me, since you know everything.',
          coach:
              'Same polarity is grammatical but sounds uncertain, so it presses less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Didn\'t you?" "Should have" is not past simple. Try again.',
          coach:
              '"Should have" keeps the modal "should" in the tag, not "did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'haven\'t you?',
          TagGrade.wrong,
          reaction:
              '"Haven\'t you?" You are dropping the modal. Finish the tag properly.',
          coach:
              'The statement already has "should", so the tag repeats "should".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 5: Scared ("nobody") ---------------------------------------
    InterrogationTurn(
      mood: SuspectMood.scared,
      targetType: InterrogationTargetType.evidenceContradiction,
      targetClaim: 'He wiped the corridor camera feed around the theft.',
      targetEvidence: 'Corridor Camera Feed',
      evidenceDecoys: ['Keycard Swipe', 'Empty Evidence Bag'],
      evidenceNote:
          'The feed is missing only the eleven minutes that matter.',
      contextNote:
          'Cameras fail all the time. A clean eleven-minute hole around the '
          'theft is not a coincidence.',
      suspectLine:
          'Nobody can prove I went back there. Nobody! You are chasing shadows.',
      detectivePrompt: 'Nobody saw you return to the locker room, ____?',
      options: [
        TagOption(
          'did they?',
          TagGrade.optimal,
          reaction:
              '...They might have. I mean - no. No one saw anything. Right?',
          coach:
              '"Nobody" is negative, so the tag is positive: did they? Use "they" for nobody.',
          stance: SuspectStance.panicked,
          mood: SuspectMood.desperate,
        ),
        TagOption(
          'didn\'t they?',
          TagGrade.partial,
          reaction:
              '"Didn\'t they?" You are arguing with yourself now. Make up your mind.',
          coach:
              'Negative subject "nobody" needs a positive tag, so "didn\'t they" is wrong polarity.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t he?',
          TagGrade.offTopic,
          reaction: '"He"? Nobody is a person, not a "he". You are slipping.',
          coach: '"Nobody" is referred to as "they", not "he".',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'wasn\'t there?',
          TagGrade.wrong,
          reaction:
              '"Wasn\'t there?" Nobody did what? That tag belongs to another sentence.',
          coach: 'The statement uses "saw" (past simple), so use "did they".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- Turn 6: Desperate (past continuous) -----------------------------
    InterrogationTurn(
      mood: SuspectMood.desperate,
      targetType: InterrogationTargetType.motive,
      targetClaim: 'He stole a junior detective\'s keycard to frame him.',
      targetEvidence: 'Borrowed Keycard',
      evidenceDecoys: ['Deposit Slip', 'Corridor Camera Feed'],
      evidenceNote:
          'The missing keycard belonged to the man he planned to blame.',
      contextNote:
          'The deposit slip shows the money. The stolen keycard shows the plan '
          'to put the blame on someone else.',
      suspectLine:
          'Fine. I was near the locker. But lots of detectives walk that '
          'hallway. That means nothing.',
      detectivePrompt: 'You were planning to blame an innocent man, ____?',
      options: [
        TagOption(
          'weren\'t you?',
          TagGrade.optimal,
          reaction:
              '...I - no! It was just a thought. A bad thought. Please...',
          coach: 'Past continuous "were planning" -> weren\'t you?',
          stance: SuspectStance.panicked,
          mood: SuspectMood.desperate,
        ),
        TagOption(
          'were you?',
          TagGrade.partial,
          reaction:
              'Was I? You cannot hear yourself, can you? That is not a charge.',
          coach:
              'Same polarity is grammatical but sounds like a guess, not a charge.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Didn\'t you?" "Were planning" keeps "were" in the tag. Not "did".',
          coach:
              'Past continuous uses "wasn\'t / weren\'t" in the tag, not "did".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'aren\'t you?',
          TagGrade.wrong,
          reaction:
              '"Aren\'t you?" That is now. We are talking about last night.',
          coach: '"Aren\'t" is present; "were planning" is past continuous.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
  ],
  mistakeTurns: {
    // ---- After a Turn 1 slip: he laughs --------------------------------
    1: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine: 'Ha! You are already fumbling. This should be easy.',
      detectivePrompt: 'You know the locker code by heart, ____?',
      options: [
        TagOption(
          'don\'t you?',
          TagGrade.optimal,
          reaction: 'I... everyone here knows the codes. It is not a secret.',
          coach:
              'Present simple "know" -> helper "do". Positive -> don\'t you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'do you?',
          TagGrade.partial,
          reaction: 'Do I? You tell me, detective.',
          coach: 'Same polarity is grammatical but sounds doubtful.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'aren\'t you?',
          TagGrade.offTopic,
          reaction: '"Aren\'t you?" Knowing is not being. Wrong verb.',
          coach: 'Use "do" for the verb "know", not "are".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'didn\'t he?',
          TagGrade.wrong,
          reaction:
              '"Didn\'t he?" Now there is a "he"? You are inventing people again.',
          coach: 'The subject is "you", so the tag must be "you".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 2 slip: he laughs --------------------------------
    2: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine: 'Still guessing? I expected more from Internal Affairs.',
      detectivePrompt: 'You didn\'t sign the evidence log, ____?',
      options: [
        TagOption(
          'did you?',
          TagGrade.optimal,
          reaction: 'I - of course I signed it. You have seen the log.',
          coach: 'Negative "didn\'t" -> positive tag: did you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.partial,
          reaction: 'Same polarity? That is not a question, that is a stutter.',
          coach: 'Repeating the negative tag sounds doubtful, not accusing.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'don\'t you?',
          TagGrade.offTopic,
          reaction:
              '"Don\'t you?" Present tense. You keep missing the timeline.',
          coach: '"Didn\'t" is past; "don\'t" is present.',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'were you?',
          TagGrade.wrong,
          reaction: '"Were you?" There is no "were" in that sentence.',
          coach: 'Repeat the helper "did", not "were".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 3 slip: he laughs --------------------------------
    3: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine: 'Heh. You are not very good at this, are you?',
      detectivePrompt: 'There are cameras in that corridor, ____?',
      options: [
        TagOption(
          'aren\'t there?',
          TagGrade.optimal,
          reaction:
              'Cameras? I - those have not worked in months. Everyone knows that.',
          coach: '"There are" -> negative tag "aren\'t there?".',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'are there?',
          TagGrade.partial,
          reaction: 'Are there? Then why are we still talking?',
          coach: 'Same polarity is grammatical but weak.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'aren\'t they?',
          TagGrade.offTopic,
          reaction: '"Aren\'t they?" The word is "there", not "they".',
          coach: 'Keep "there" in the tag: "aren\'t there".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'isn\'t there?',
          TagGrade.wrong,
          reaction: '"Isn\'t there?" Cameras. Plural. Keep up.',
          coach: '"There are" is plural, so use "aren\'t there".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 4 slip: he laughs --------------------------------
    4: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine: 'Last warning, detective. You are embarrassing yourself.',
      detectivePrompt: 'You couldn\'t have missed the alarm, ____?',
      options: [
        TagOption(
          'could you?',
          TagGrade.optimal,
          reaction: 'I - the alarm was off. I swear it was already off.',
          coach: 'Negative modal "couldn\'t" -> positive tag: could you?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'couldn\'t you?',
          TagGrade.partial,
          reaction: 'Same polarity? That is a guess dressed up as a question.',
          coach: 'Same polarity sounds doubtful and presses less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'didn\'t you?',
          TagGrade.offTopic,
          reaction: '"Didn\'t you?" "Could have" keeps "could", not "did".',
          coach: 'The statement has "could", so repeat "could".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'were you?',
          TagGrade.wrong,
          reaction: '"Were you?" Could you what? Use the modal.',
          coach: 'Repeat the modal "could" in the tag.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
    // ---- After a Turn 5 slip: he laughs --------------------------------
    5: InterrogationTurn(
      mood: SuspectMood.laughing,
      suspectLine:
          'Everyone in this precinct respects me. You are the only one who does not.',
      detectivePrompt: 'Everyone here trusts you, ____?',
      options: [
        TagOption(
          'don\'t they?',
          TagGrade.optimal,
          reaction:
              'They... they do. Don\'t they? Why are you smiling like that?',
          coach: '"Everyone" is treated as "they", so: don\'t they?',
          stance: SuspectStance.hesitant,
          mood: SuspectMood.nervous,
        ),
        TagOption(
          'do they?',
          TagGrade.partial,
          reaction: 'Do they? What have you heard? What did they say?',
          coach:
              'Same polarity is grammatical but sounds uncertain - it presses less.',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
        TagOption(
          'doesn\'t he?',
          TagGrade.offTopic,
          reaction: '"He"? Everyone is not a "he". You are sloppy today.',
          coach: '"Everyone" takes "they", not "he".',
          stance: SuspectStance.calm,
          mood: SuspectMood.angry,
        ),
        TagOption(
          'isn\'t it?',
          TagGrade.wrong,
          reaction: '"Isn\'t it?" People are not an "it", detective.',
          coach: '"Everyone" refers to people, so use "they", not "it".',
          stance: SuspectStance.calm,
          mood: SuspectMood.smug,
        ),
      ],
    ),
  },
);
