import '../models/spectrum_question.dart';
import '../screens/matches/matches_screen.dart';

class DemoService {
  // 12 sample profiles. Photos are consented stock portraits from randomuser.me
  // (loaded at runtime; cards fall back to an icon if offline). `seed` drives a
  // deterministic answer set; `videoPrompt` is sample copy for the feature demo.
  static const List<Map<String, dynamic>> fakeProfiles = [
    {'uid':'demo_001','firstName':'Sarah','lastName':'M.','seed':11,'photoUrl':'https://randomuser.me/api/portraits/women/44.jpg','roomTier':'study','isVerified':true,'bio':'Bookshop owner by day, amateur astronomer by night. I believe the best conversations happen over a slow dinner.','occupation':'Bookshop owner','education':"Bachelor's degree",'city':'Tulsa, OK','videoPrompt':'The way to win me over is… a used bookstore and no agenda.'},
    {'uid':'demo_002','firstName':'James','lastName':'K.','seed':23,'photoUrl':'https://randomuser.me/api/portraits/men/32.jpg','roomTier':'parlor','isVerified':false,'bio':'Architect with a weakness for old maps and strong coffee. Ask me about my sourdough.','occupation':'Architect','education':"Master's degree",'city':'Oklahoma City, OK'},
    {'uid':'demo_003','firstName':'Elena','lastName':'R.','seed':37,'photoUrl':'https://randomuser.me/api/portraits/women/68.jpg','roomTier':'chaise','isVerified':true,'bio':"Chef and traveler. I've cooked in 14 countries and I'm just getting started.",'occupation':'Executive chef','education':'Trade / vocational certification','city':'Edmond, OK','videoPrompt':'A perfect first date is… I cook, you pick the music.'},
    {'uid':'demo_004','firstName':'Marcus','lastName':'T.','seed':41,'photoUrl':'https://randomuser.me/api/portraits/men/54.jpg','roomTier':'study','isVerified':true,'bio':'High school history teacher who coaches debate on weekends. I think deeply and argue well.','occupation':'Teacher','education':"Master's degree",'city':'Norman, OK'},
    {'uid':'demo_005','firstName':'Priya','lastName':'N.','seed':53,'photoUrl':'https://randomuser.me/api/portraits/women/12.jpg','roomTier':'parlor','isVerified':false,'bio':'Data scientist who paints on weekends. Equally comfortable with spreadsheets and canvases.','occupation':'Data scientist','education':'Doctoral degree (PhD)','city':'Stillwater, OK','videoPrompt':'Something I could talk about for hours… color theory, weirdly.'},
    {'uid':'demo_006','firstName':'Daniel','lastName':'B.','seed':67,'photoUrl':'https://randomuser.me/api/portraits/men/76.jpg','roomTier':'chaise','isVerified':true,'bio':'ER nurse, trail runner, terrible at chess but I keep trying. Calm in a crisis, chaotic in a kitchen.','occupation':'ER nurse','education':"Bachelor's degree",'city':'Tulsa, OK'},
    {'uid':'demo_007','firstName':'Aisha','lastName':'F.','seed':71,'photoUrl':'https://randomuser.me/api/portraits/women/90.jpg','roomTier':'study','isVerified':true,'bio':'Civil-rights attorney who unwinds with jazz vinyl and long walks. I ask a lot of questions.','occupation':'Attorney','education':'Doctoral degree (PhD)','city':'Oklahoma City, OK','videoPrompt':'My most controversial (harmless) opinion… cereal is a soup.'},
    {'uid':'demo_008','firstName':'Tyler','lastName':'W.','seed':83,'photoUrl':'https://randomuser.me/api/portraits/men/18.jpg','roomTier':'parlor','isVerified':false,'bio':'Woodworker and part-time musician. I made the table you would eat breakfast at.','occupation':'Furniture maker','education':'Some college','city':'Broken Arrow, OK'},
    {'uid':'demo_009','firstName':'Nadia','lastName':'S.','seed':97,'photoUrl':'https://randomuser.me/api/portraits/women/33.jpg','roomTier':'chaise','isVerified':true,'bio':'Documentary producer. I collect stories and vintage cameras. Let me film your grandmother.','occupation':'Producer','education':"Master's degree",'city':'Norman, OK','videoPrompt':'The best trip I ever took… a month across Portugal with no plan.'},
    {'uid':'demo_010','firstName':'Chris','lastName':'D.','seed':101,'photoUrl':'https://randomuser.me/api/portraits/men/9.jpg','roomTier':'study','isVerified':false,'bio':'Software engineer who bakes competitively. My love language is a well-timed spreadsheet.','occupation':'Software engineer','education':"Bachelor's degree",'city':'Edmond, OK'},
    {'uid':'demo_011','firstName':'Bianca','lastName':'L.','seed':113,'photoUrl':'https://randomuser.me/api/portraits/women/57.jpg','roomTier':'parlor','isVerified':true,'bio':'Veterinarian with three rescue dogs and zero regrets. Kindness is my whole personality.','occupation':'Veterinarian','education':'Doctoral degree (PhD)','city':'Tulsa, OK','videoPrompt':'I get way too competitive about… trivia night. Sorry in advance.'},
    {'uid':'demo_012','firstName':'Owen','lastName':'P.','seed':127,'photoUrl':'https://randomuser.me/api/portraits/men/85.jpg','roomTier':'chaise','isVerified':true,'bio':'Marine biologist, ocean photographer, hopeless romantic. I will absolutely narrate the aquarium.','occupation':'Marine biologist','education':"Master's degree",'city':'Oklahoma City, OK'},
  ];

  // Deterministic per-profile answers across ALL tier-1 questions (values 20..80).
  static Map<String, SpectrumAnswer> _answersForSeed(int seed) {
    final map = <String, SpectrumAnswer>{};
    int s = seed & 0x7fffffff;
    for (final q in kTier1Questions) {
      s = (s * 1103515245 + 12345) & 0x7fffffff; // simple LCG for varied values
      final v = 20 + (s % 61); // 20..80
      map[q.id] = SpectrumAnswer(questionId: q.id, value: v, skipped: false, answeredAt: DateTime.now());
    }
    return map;
  }

  static Map<String, SpectrumAnswer> get myDemoAnswers {
    final vals = {'personality_1':35,'personality_2':72,'personality_3':82,'personality_4':42,'personality_5':72,'social_1':28,'social_2':62,'social_3':38,'social_4':78,'social_5':48,'values_1':88,'values_2':68,'values_3':80,'values_4':62,'values_5':72,'relationship_1':78,'relationship_2':62,'relationship_3':72,'relationship_4':58,'relationship_5':82};
    return vals.map((k, v) => MapEntry(k, SpectrumAnswer(
      questionId: k, value: v, skipped: false, answeredAt: DateTime.now())));
  }

  /// Build demo matches. Pass [myAnswers] (from the interactive demo quiz) to
  /// score against the viewer's own answers; defaults to a fixed sample set.
  static List<MatchResult> buildDemoMatches({Map<String, SpectrumAnswer>? myAnswers}) {
    final mine = myAnswers ?? myDemoAnswers;
    final matches = <MatchResult>[];
    for (final profile in fakeProfiles) {
      final theirAnswers = _answersForSeed(profile['seed'] as int);
      double overallScore = 0; int count = 0;
      for (final id in mine.keys) {
        if (theirAnswers.containsKey(id)) {
          overallScore += (100 - (mine[id]!.value - theirAnswers[id]!.value).abs()) / 100;
          count++;
        }
      }
      if (count > 0) overallScore = (overallScore / count) * 100;
      final categoryScores = <String, double>{};
      for (final category in ['personality', 'social', 'values', 'relationships']) {
        final catIds = kTier1Questions.where((q) => q.category == category).map((q) => q.id).toSet();
        double catScore = 0; int catCount = 0;
        for (final id in catIds) {
          if (mine.containsKey(id) && theirAnswers.containsKey(id)) {
            catScore += (100 - (mine[id]!.value - theirAnswers[id]!.value).abs()) / 100;
            catCount++;
          }
        }
        categoryScores[category] = catCount > 0 ? (catScore / catCount) * 100 : 0;
      }
      matches.add(MatchResult(
        uid: profile['uid'] as String,
        firstName: profile['firstName'] as String,
        lastName: profile['lastName'] as String?,
        photoUrl: profile['photoUrl'] as String?,
        roomTier: profile['roomTier'] as String,
        overallScore: overallScore,
        categoryScores: categoryScores,
        theirAnswers: theirAnswers,
        isVerified: profile['isVerified'] as bool? ?? false,
      ));
    }
    matches.sort((a, b) => b.overallScore.compareTo(a.overallScore));
    return matches;
  }

  static String? videoPromptFor(String uid) {
    for (final p in fakeProfiles) {
      if (p['uid'] == uid) return p['videoPrompt'] as String?;
    }
    return null;
  }
}
