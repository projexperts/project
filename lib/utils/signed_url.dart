import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> fetchSignedUrl(String videoUrl) async {
  final uri = Uri.parse('https://your-backend.com/signed-url?url=$videoUrl');
  final res = await http.get(uri);
  if (res.statusCode != 200) throw Exception('Failed to get signed URL');
  final data = jsonDecode(res.body);
  return data['signedUrl'];
}
