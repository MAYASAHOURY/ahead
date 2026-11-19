// Test fixture for .semgrep/rules/ahead-dart.yml. Intentionally insecure code.
// Excluded from flutter analyze and from real scans (.semgrepignore).

void moodle() {
  // ruleid: ahead-moodle-password-login
  final url = 'https://moodle.example.ac.il/login/token.php?username=u&password=p';
  // ok: ahead-moodle-password-login
  final launch = 'https://moodle.example.ac.il/admin/tool/mobile/launch.php';
}

void urls() {
  // ruleid: ahead-insecure-http-url
  final a = 'http://api.example.com/v1';
  // ok: ahead-insecure-http-url
  final b = 'https://api.example.com/v1';
  // ok: ahead-insecure-http-url
  final c = 'http://localhost:8080/dev';
  // ok: ahead-insecure-http-url
  final d = 'http://10.0.2.2:8080/emulator';
}

void tls(HttpClient client) {
  // ruleid: ahead-certificate-check-override
  client.badCertificateCallback = (cert, host, port) => true;
}

Future<void> storage(SharedPreferences prefs, FlutterSecureStorage secure) async {
  // ruleid: ahead-secret-in-shared-preferences
  await prefs.setString('moodle_token', token);
  // ruleid: ahead-secret-in-shared-preferences
  await prefs.setString('refreshToken', t);
  // ok: ahead-secret-in-shared-preferences
  await prefs.setString('theme_mode', 'dark');
  // ok: ahead-secret-in-shared-preferences
  await secure.write(key: 'moodle_token', value: token);
}

void logging(String token, String courseName) {
  // ruleid: ahead-sensitive-value-logged
  print('moodle token: $token');
  // ruleid: ahead-sensitive-value-logged
  debugPrint(accessToken);
  // ok: ahead-sensitive-value-logged
  debugPrint('loaded course $courseName');
}

void webview(WebViewController controller) {
  // ruleid: ahead-oauth-in-webview
  controller.loadRequest(Uri.parse('https://accounts.google.com/o/oauth2/v2/auth'));
  // ok: ahead-oauth-in-webview
  controller.loadRequest(Uri.parse('https://example.com/help'));
}
