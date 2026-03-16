import 'dart:convert';
import 'package:http/http.dart' as http;

class AnalyseService {
  static const String _baseUrl = 'http://localhost:3000';

  static Future<Map<String, dynamic>> analyserSymptomes({
    required String symptomes,
    required List<String> tags,
    Map<String, dynamic>? profil,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/analyse'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'symptomes': symptomes,
        'tags': tags,
        'profil': profil ?? {},
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors de l\'analyse');
    }
  }
}