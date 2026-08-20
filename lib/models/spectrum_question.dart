class SpectrumQuestion {
  final String id;
  final String question;
  final String leftLabel;
  final String rightLabel;
  final String category;
  final int tier;
  const SpectrumQuestion({
    required this.id,
    required this.question,
    required this.leftLabel,
    required this.rightLabel,
    required this.category,
    this.tier = 1,
  });
}

class SpectrumAnswer {
  final String questionId;
  final int value;
  final bool skipped;
  final DateTime answeredAt;
  const SpectrumAnswer({
    required this.questionId,
    required this.value,
    required this.skipped,
    required this.answeredAt,
  });
  Map<String, dynamic> toMap() => {
    'questionId': questionId,
    'value': value,
    'skipped': skipped,
    'answeredAt': answeredAt.toIso8601String(),
  };
}

// ─── Tier 1 — The Parlor ─────────────────────────────────────────────────────
const List<SpectrumQuestion> kTier1Questions = [
  SpectrumQuestion(id: 'personality_1', question: "I'm the life of the party", leftLabel: "What's a party?", rightLabel: "I am the party", category: 'personality', tier: 1),
  SpectrumQuestion(id: 'personality_2', question: "When making decisions, I lead with...", leftLabel: "My head — logic first", rightLabel: "My heart — feelings first", category: 'personality', tier: 1),
  SpectrumQuestion(id: 'personality_3', question: "I think about the future...", leftLabel: "One day at a time", rightLabel: "I have a 10-year plan", category: 'personality', tier: 1),
  SpectrumQuestion(id: 'personality_4', question: "My ideal Saturday looks like...", leftLabel: "Spontaneous adventure", rightLabel: "Cozy plans I made weeks ago", category: 'personality', tier: 1),
  SpectrumQuestion(id: 'personality_5', question: "When I fail at something...", leftLabel: "I move on quickly", rightLabel: "I analyze it for weeks", category: 'personality', tier: 1),
  SpectrumQuestion(id: 'social_1', question: "After a long week, I recharge by...", leftLabel: "Going out with people", rightLabel: "Staying in alone", category: 'social', tier: 1),
  SpectrumQuestion(id: 'social_2', question: "My social battery...", leftLabel: "Never runs out", rightLabel: "Drains fast", category: 'social', tier: 1),
  SpectrumQuestion(id: 'social_3', question: "I prefer...", leftLabel: "A huge circle of friends", rightLabel: "Two or three I really trust", category: 'social', tier: 1),
  SpectrumQuestion(id: 'social_4', question: "At a party I don't know anyone at...", leftLabel: "I'm everyone's new best friend", rightLabel: "I'm finding the dog", category: 'social', tier: 1),
  SpectrumQuestion(id: 'social_5', question: "My phone usage is...", leftLabel: "Always on, always reachable", rightLabel: "What phone?", category: 'social', tier: 1),
  SpectrumQuestion(id: 'values_1', question: "In life, I prioritize...", leftLabel: "Experiences and memories", rightLabel: "Security and stability", category: 'values', tier: 1),
  SpectrumQuestion(id: 'values_2', question: "My approach to rules is...", leftLabel: "Rules are suggestions", rightLabel: "Rules exist for good reason", category: 'values', tier: 1),
  SpectrumQuestion(id: 'values_3', question: "I want kids", leftLabel: "Hard no, never", rightLabel: "As many as possible", category: 'values', tier: 1),
  SpectrumQuestion(id: 'values_4', question: "Where I want to live", leftLabel: "Small town, front porch", rightLabel: "NYC penthouse forever", category: 'values', tier: 1),
  SpectrumQuestion(id: 'values_5', question: "My relationship with ambition is...", leftLabel: "Content with enough", rightLabel: "Always reaching higher", category: 'values', tier: 1),
  SpectrumQuestion(id: 'relationship_1', question: "How many people have you dated?", leftLabel: "You'd be my first", rightLabel: "I genuinely can't remember", category: 'relationships', tier: 1),
  SpectrumQuestion(id: 'relationship_2', question: "My love language is...", leftLabel: "Acts of service", rightLabel: "Physical touch, always", category: 'relationships', tier: 1),
  SpectrumQuestion(id: 'relationship_3', question: "I need alone time...", leftLabel: "What's alone time?", rightLabel: "I recharge in solitude", category: 'relationships', tier: 1),
  SpectrumQuestion(id: 'relationship_4', question: "How quickly do you catch feelings?", leftLabel: "I'm basically a robot", rightLabel: "Already planning the wedding", category: 'relationships', tier: 1),
  SpectrumQuestion(id: 'relationship_5', question: "My relationship pace", leftLabel: "Let's take it very slow", rightLabel: "All in, day one", category: 'relationships', tier: 1),
];

// ─── Tier 2 — The Study ──────────────────────────────────────────────────────
const List<SpectrumQuestion> kTier2Questions = [
  SpectrumQuestion(id: 'study_1', question: "When it comes to money, I'm more...", leftLabel: "Spend to enjoy life now", rightLabel: "Save and build for the future", category: 'money', tier: 2),
  SpectrumQuestion(id: 'study_2', question: "My relationship with family is...", leftLabel: "I keep healthy distance", rightLabel: "Family is everything to me", category: 'family', tier: 2),
  SpectrumQuestion(id: 'study_3', question: "When I disagree with someone I care about...", leftLabel: "Work through it immediately", rightLabel: "Need space before talking", category: 'conflict', tier: 2),
  SpectrumQuestion(id: 'study_4', question: "Children in my future are...", leftLabel: "Not part of my plan", rightLabel: "Central to what I want", category: 'family', tier: 2),
  SpectrumQuestion(id: 'study_5', question: "My political views are generally...", leftLabel: "Progressive", rightLabel: "Conservative", category: 'values', tier: 2),
  SpectrumQuestion(id: 'study_6', question: "Success is determined by...", leftLabel: "Mostly hard work", rightLabel: "Mostly natural talent", category: 'values', tier: 2),
  SpectrumQuestion(id: 'study_7', question: "Religion and faith in my life are...", leftLabel: "Not relevant to me", rightLabel: "A daily foundation", category: 'values', tier: 2),
  SpectrumQuestion(id: 'study_8', question: "When I think about where I'll live in 10 years...", leftLabel: "Could be anywhere", rightLabel: "Planted where I am", category: 'lifestyle', tier: 2),
  SpectrumQuestion(id: 'study_9', question: "My relationship with alcohol is...", leftLabel: "I don't drink", rightLabel: "It's part of my social life", category: 'lifestyle', tier: 2),
  SpectrumQuestion(id: 'study_10', question: "Career ambition vs. life balance — I lean toward...", leftLabel: "Life over career", rightLabel: "Career drives me", category: 'ambition', tier: 2),
  SpectrumQuestion(id: 'study_11', question: "When a relationship gets hard, my instinct is...", leftLabel: "Work through it", rightLabel: "Reconsider the fit", category: 'relationships', tier: 2),
  SpectrumQuestion(id: 'study_12', question: "I handle stress by...", leftLabel: "Turning inward", rightLabel: "Reaching out to others", category: 'personality', tier: 2),
  SpectrumQuestion(id: 'study_13', question: "Adventure in my life is...", leftLabel: "A nice occasional thing", rightLabel: "Non-negotiable", category: 'lifestyle', tier: 2),
  SpectrumQuestion(id: 'study_14', question: "I think people fundamentally are...", leftLabel: "Self-interested", rightLabel: "Inherently good", category: 'values', tier: 2),
  SpectrumQuestion(id: 'study_15', question: "My diet and health practices are...", leftLabel: "Relaxed, I enjoy everything", rightLabel: "Intentional and disciplined", category: 'lifestyle', tier: 2),
  SpectrumQuestion(id: 'study_16', question: "I process emotions...", leftLabel: "Privately, on my own", rightLabel: "By talking them through", category: 'personality', tier: 2),
  SpectrumQuestion(id: 'study_17', question: "Pets in a relationship are...", leftLabel: "Not my thing", rightLabel: "Part of the family", category: 'lifestyle', tier: 2),
  SpectrumQuestion(id: 'study_18', question: "When someone wrongs me, I...", leftLabel: "Move on quickly", rightLabel: "Take a long time to forgive", category: 'conflict', tier: 2),
  SpectrumQuestion(id: 'study_19', question: "I show love primarily through...", leftLabel: "Words and affirmation", rightLabel: "Actions and presence", category: 'relationships', tier: 2),
  SpectrumQuestion(id: 'study_20', question: "My relationship with ambition is...", leftLabel: "Content with enough", rightLabel: "Always reaching higher", category: 'ambition', tier: 2),
];

// ─── Tier 3 — The Chaise ─────────────────────────────────────────────────────
const List<SpectrumQuestion> kTier3Questions = [
  SpectrumQuestion(id: 'chaise_1', question: "My biggest fear in a relationship is...", leftLabel: "Being abandoned", rightLabel: "Losing myself", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_2', question: "Emotional vulnerability with a partner feels...", leftLabel: "Terrifying", rightLabel: "Natural and necessary", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_3', question: "I need alone time in a relationship...", leftLabel: "Rarely — I want togetherness", rightLabel: "Regularly — it recharges me", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_4', question: "Past relationships have made me...", leftLabel: "More guarded", rightLabel: "More open", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_5', question: "The thing I most want a partner to understand is...", leftLabel: "My need for space", rightLabel: "My need for closeness", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_6', question: "Physical intimacy in a relationship is...", leftLabel: "Nice but not central", rightLabel: "A primary love language", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_7', question: "I believe love requires...", leftLabel: "Constant effort", rightLabel: "Ease and natural flow", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_8', question: "My attachment style leans...", leftLabel: "Avoidant", rightLabel: "Anxious", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_9', question: "When I'm hurting, I want my partner to...", leftLabel: "Give me space", rightLabel: "Pull me close", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_10', question: "I expect a partner to...", leftLabel: "Maintain their own life fully", rightLabel: "Prioritize us above most things", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_11', question: "Talking about the future with a partner...", leftLabel: "Makes me anxious", rightLabel: "Excites me", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_12', question: "My emotional needs are...", leftLabel: "Simple and few", rightLabel: "Deep and complex", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_13', question: "I've been hurt by someone I loved...", leftLabel: "Not significantly", rightLabel: "In ways that still shape me", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_14', question: "I feel most loved when...", leftLabel: "I'm given freedom", rightLabel: "I'm chosen consistently", category: 'intimacy', tier: 3),
  SpectrumQuestion(id: 'chaise_15', question: "What I want most in a relationship is...", leftLabel: "A companion for life", rightLabel: "A deep soul connection", category: 'intimacy', tier: 3),
];

// All questions combined
const List<SpectrumQuestion> kAllQuestions = [
  ...kTier1Questions,
  ...kTier2Questions,
  ...kTier3Questions,
];
