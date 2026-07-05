import 'package:http/http.dart' as http;

void main() async {
  try {
    final res = await http.get(Uri.parse('https://attendobackend-production.up.railway.app/api-docs-json'));
    // Sometimes it's /v3/api-docs or /swagger-json
    final endpoints = ['/v3/api-docs', '/swagger.json', '/api/docs-json'];
    for (var ep in endpoints) {
      final r = await http.get(Uri.parse('https://attendobackend-production.up.railway.app' + ep));
      if (r.statusCode == 200) {
        print('Found JSON at $ep');
        print(r.body.substring(0, 500));
        return;
      }
    }
  } catch (e) {
    print(e);
  }
}
