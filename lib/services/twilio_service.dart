import 'dart:convert';
import 'package:http/http.dart' as http;

class PSVerifyService {
  static const String _baseUrl = 'https://sendotp-2hn5jhqeca-uc.a.run.app';

  static const String _reviewerPhone = '+15550001234';
  static const String _reviewerCode  = '123456';

  static Future<PSResult> sendOtp(String phoneE164) async {
    // App reviewer bypass
    if (phoneE164 == _reviewerPhone) return PSResult.ok();
    try {
      final res = await http.post(
        Uri.parse('https://sendotp-2hn5jhqeca-uc.a.run.app'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phoneE164}),
      ).timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) return PSResult.ok();
      final body = _safeJson(res.body);
      return PSResult.err(body['message'] ?? 'Could not send code. Try again.');
    } catch (_) {
      return PSResult.err('Network error. Check your connection.');
    }
  }

  static Future<PSResult> verifyOtp({
    required String phoneE164,
    required String code,
  }) async {
    // App reviewer bypass
    if (phoneE164 == _reviewerPhone && code == _reviewerCode) {
      return PSResult.ok(token: 'reviewer_bypass_token');
    }
    try {
      final res = await http.post(
        Uri.parse('https://verifyotp-2hn5jhqeca-uc.a.run.app'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phone': phoneE164, 'code': code}),
      ).timeout(const Duration(seconds: 15));

      if (res.statusCode == 200) {
        final body = _safeJson(res.body);
        return PSResult.ok(token: body['firebaseToken']);
      }
      return PSResult.err('Incorrect code. Please try again.');
    } catch (_) {
      return PSResult.err('Network error. Check your connection.');
    }
  }

  static Map<String, dynamic> _safeJson(String body) {
    try { return jsonDecode(body) as Map<String, dynamic>; }
    catch (_) { return {}; }
  }
}

class PSResult {
  final bool success;
  final String? error;
  final String? token;

  PSResult._({required this.success, this.error, this.token});
  factory PSResult.ok({String? token}) => PSResult._(success: true, token: token);
  factory PSResult.err(String msg)     => PSResult._(success: false, error: msg);
}
