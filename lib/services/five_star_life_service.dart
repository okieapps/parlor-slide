/// FiveStarLife integration — STUB.
///
/// Ben: replace `suggestDateIdeas` with real FiveStarLife API calls once you
/// have their API base URL + key (wire it like `twilio_service.dart` via http).
/// For now it returns curated placeholder ideas so the date-planning UI is
/// fully functional without the integration.
class FiveStarLifeService {
  static bool get isConfigured => false;

  static Future<List<String>> suggestDateIdeas({String? location}) async {
    // TODO(ben): call the FiveStarLife API here and map results to idea strings.
    return const [
      'Coffee & a bookshop stroll',
      'Sunset walk, then dessert',
      'Cooking class for two',
      'Live music at a local venue',
      'Art museum, then dinner',
      'Farmers market morning',
    ];
  }
}
