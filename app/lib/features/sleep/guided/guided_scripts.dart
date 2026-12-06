/// Wakara's own guided sessions, read aloud by the phone's built-in voice.
///
/// All text here is original. Sessions are for relaxation only and make no
/// health claims.
enum GuidedKind { relaxation, meditation, story }

extension GuidedKindLabel on GuidedKind {
  String get label => switch (this) {
    GuidedKind.relaxation => 'Guided relaxation',
    GuidedKind.meditation => 'Meditation',
    GuidedKind.story => 'Sleep story',
  };
}

class GuidedLine {
  const GuidedLine(this.text, {this.pauseSeconds = 3});
  final String text;

  /// Silence after the line, so there is time to follow along.
  final int pauseSeconds;
}

class GuidedScript {
  const GuidedScript({
    required this.id,
    required this.title,
    required this.kind,
    required this.summary,
    required this.lines,
  });

  final String id;
  final String title;
  final GuidedKind kind;
  final String summary;
  final List<GuidedLine> lines;

  /// Rough length: about 2.6 spoken words per second at the slow rate used,
  /// plus the pauses.
  Duration get estimatedLength {
    var seconds = 0.0;
    for (final l in lines) {
      seconds += l.text.split(RegExp(r'\s+')).length / 2.6 + l.pauseSeconds;
    }
    return Duration(seconds: seconds.round());
  }
}

const guidedScripts = <GuidedScript>[
  GuidedScript(
    id: 'body_scan',
    title: 'Body scan',
    kind: GuidedKind.relaxation,
    summary: 'Let each part of the body grow heavy, from feet to forehead.',
    lines: [
      GuidedLine(
        'Settle into bed, and let your arms rest by your sides.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'There is nothing you need to do now. Just follow my voice, or drift away from it. Either is fine.',
        pauseSeconds: 5,
      ),
      GuidedLine('Take a slow breath in through your nose.', pauseSeconds: 4),
      GuidedLine('And let it go, slowly, through your mouth.', pauseSeconds: 6),
      GuidedLine(
        'Bring your attention to your feet. Notice the weight of them against the bed.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'Let them grow heavy. Let them sink a little further down.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Now your ankles and calves. Let any tightness there soften.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Your knees. Your thighs. Heavy, and warm, and still.',
        pauseSeconds: 8,
      ),
      GuidedLine('Your hips settle into the mattress.', pauseSeconds: 6),
      GuidedLine(
        'Notice your belly rising and falling on its own. You do not have to manage it.',
        pauseSeconds: 10,
      ),
      GuidedLine(
        'Your lower back loosens. Your upper back spreads out across the bed.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Let your shoulders drop away from your ears.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Your arms are heavy. Your hands are heavy. Your fingers are loose.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Soften your neck, and let your head be fully held by the pillow.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Unclench your jaw. Let your tongue rest. Let your cheeks go slack.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Smooth the small muscles around your eyes, and across your forehead.',
        pauseSeconds: 10,
      ),
      GuidedLine(
        'Your whole body is heavy now, from your feet to the top of your head.',
        pauseSeconds: 10,
      ),
      GuidedLine(
        'If thoughts arrive, let them pass by like cars on a distant road.',
        pauseSeconds: 12,
      ),
      GuidedLine(
        'Stay here, resting, for as long as you like.',
        pauseSeconds: 15,
      ),
      GuidedLine('Goodnight.', pauseSeconds: 2),
    ],
  ),
  GuidedScript(
    id: 'tense_release',
    title: 'Tense and release',
    kind: GuidedKind.relaxation,
    summary:
        'Gently tighten then relax each muscle group to let go of tension.',
    lines: [
      GuidedLine(
        'Lie comfortably. We will tense each area for a few seconds, then let it go.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'Only tense gently. It should never hurt. Skip any area that is sore.',
        pauseSeconds: 4,
      ),
      GuidedLine('Curl your toes, and hold.', pauseSeconds: 5),
      GuidedLine('And release. Feel the difference.', pauseSeconds: 8),
      GuidedLine(
        'Press your heels down and tighten your calves. Hold.',
        pauseSeconds: 5,
      ),
      GuidedLine('And let go.', pauseSeconds: 8),
      GuidedLine('Squeeze your thighs together. Hold.', pauseSeconds: 5),
      GuidedLine(
        'And release. Let your legs fall open slightly.',
        pauseSeconds: 8,
      ),
      GuidedLine('Make two fists, and hold.', pauseSeconds: 5),
      GuidedLine(
        'And open your hands. Let your fingers uncurl.',
        pauseSeconds: 8,
      ),
      GuidedLine(
        'Lift your shoulders up towards your ears. Hold.',
        pauseSeconds: 5,
      ),
      GuidedLine('And drop them. Let them fall.', pauseSeconds: 8),
      GuidedLine(
        'Scrunch up your face, eyes and nose and mouth. Hold.',
        pauseSeconds: 5,
      ),
      GuidedLine('And let it all smooth out.', pauseSeconds: 10),
      GuidedLine(
        'Now notice your whole body, looser than when we began.',
        pauseSeconds: 10,
      ),
      GuidedLine(
        'Breathe slowly, and let the stillness carry you towards sleep.',
        pauseSeconds: 15,
      ),
    ],
  ),
  GuidedScript(
    id: 'counting_breath',
    title: 'Counting breaths',
    kind: GuidedKind.meditation,
    summary: 'A simple focus on the breath, counting from one to ten.',
    lines: [
      GuidedLine(
        'Close your eyes, and notice where you feel your breath most clearly.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'Perhaps at the nose. Perhaps in the chest, or the belly.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'On your next out-breath, silently count one.',
        pauseSeconds: 6,
      ),
      GuidedLine('On the next out-breath, two.', pauseSeconds: 8),
      GuidedLine(
        'Keep counting each out-breath, up to ten, then start again at one.',
        pauseSeconds: 20,
      ),
      GuidedLine(
        'If you lose count, that is completely normal. Simply begin again at one.',
        pauseSeconds: 25,
      ),
      GuidedLine(
        'No need to breathe in any special way. Just notice, and count.',
        pauseSeconds: 30,
      ),
      GuidedLine(
        'If the counting fades and you begin to drift, let it.',
        pauseSeconds: 30,
      ),
      GuidedLine(
        'Rest here. Breathing, and counting, or not counting at all.',
        pauseSeconds: 20,
      ),
    ],
  ),
  GuidedScript(
    id: 'lighthouse',
    title: 'The lighthouse keeper',
    kind: GuidedKind.story,
    summary: 'A quiet evening on a small island, as the lamp turns slowly.',
    lines: [
      GuidedLine(
        'On a small island, at the end of a long grey pier, there is a lighthouse.',
        pauseSeconds: 3,
      ),
      GuidedLine(
        'Its keeper is an old woman called Maren, and tonight her work is nearly done.',
        pauseSeconds: 3,
      ),
      GuidedLine(
        'She climbs the spiral stairs one last time, counting them as she always does. Ninety-two.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'At the top, the great lamp is already turning, sweeping its slow beam across the water.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'She wipes a little salt from the glass with a soft cloth, and checks the oil, and listens.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'The sea is calm tonight. It breathes against the rocks below, in, and out.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'Far away, a fishing boat is heading home. Its small light blinks, and the beam finds it, and passes on.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'Maren goes back down the stairs. Ninety-two again.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'In her kitchen the stove is warm. She fills the kettle and sets it on the heat.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'While it hums, she lays out a cup, and a spoon, and a little jar of honey.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'The cat, who has no name but answers to most things, jumps onto the chair beside her.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'She drinks her tea by the window. The beam passes over the water. Over, and back. Over, and back.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'Outside, the wind has dropped. The gulls have gone quiet in the cliffs.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'She rinses the cup and leaves it upside down to dry.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'Her bed is under the eaves, with a thick wool blanket the colour of sand.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'She pulls it up to her chin. Through the small round window, the light sweeps past, steady and patient.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'The lamp will turn all night without her. It always has.',
        pauseSeconds: 6,
      ),
      GuidedLine('The sea breathes in. The sea breathes out.', pauseSeconds: 8),
      GuidedLine(
        'And Maren sleeps, and the island sleeps, and the light keeps turning.',
        pauseSeconds: 15,
      ),
    ],
  ),
  GuidedScript(
    id: 'night_train',
    title: 'The slow night train',
    kind: GuidedKind.story,
    summary: 'A sleeper carriage rolling gently through the countryside.',
    lines: [
      GuidedLine(
        'The night train leaves the city a little after ten.',
        pauseSeconds: 3,
      ),
      GuidedLine(
        'Your compartment is small and warm, with a narrow bed made up with crisp white sheets.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'There is a reading lamp, a folded towel, and a little bottle of water on the shelf.',
        pauseSeconds: 4,
      ),
      GuidedLine(
        'The platform slides away. The station lights grow smaller, then disappear.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'Soon there are only the lights of houses, scattered and orange, and then fewer, and then none.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'The wheels find their rhythm on the rails. A soft, steady pattern, again and again.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'Somewhere ahead, the engine sounds a low note as you pass a sleeping village.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'You change into soft clothes and climb under the covers. The sheets are cool, then warm.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'The carriage sways gently, like a hammock, like a boat at anchor.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'Through a gap in the blind you see a field silver with moonlight, and a line of dark trees.',
        pauseSeconds: 5,
      ),
      GuidedLine(
        'A river appears beside the track, wide and slow, and follows you for a while.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'There is nowhere you need to be until morning. The train is doing all the travelling for you.',
        pauseSeconds: 6,
      ),
      GuidedLine(
        'You switch off the reading lamp. The compartment is dark and quiet and safe.',
        pauseSeconds: 6,
      ),
      GuidedLine('The wheels keep their gentle rhythm.', pauseSeconds: 8),
      GuidedLine(
        'The miles pass beneath you, one after another, slow and easy.',
        pauseSeconds: 10,
      ),
      GuidedLine('And you sleep, all the way to the sea.', pauseSeconds: 15),
    ],
  ),
];
