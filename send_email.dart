import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  print('Server listening on port 8080');

  await for (HttpRequest request in server) {
    if (request.method == 'POST' && request.uri.path == '/send-email') {
      try {
        final content = await utf8.decoder.bind(request).join();
        final data = jsonDecode(content);

        final toEmail = data['to'];
        final subject = data['subject'];
        final body = data['body'];

        final response = await sendEmail(toEmail, subject, body);

        request.response
          ..statusCode = response ? 200 : 500
          ..write(response ? 'Email sent' : 'Failed to send email')
          ..close();
      } catch (e) {
        request.response
          ..statusCode = 400
          ..write('Invalid request: $e')
          ..close();
      }
    } else {
      request.response
        ..statusCode = 404
        ..write('Not found')
        ..close();
    }
  }
}

Future<bool> sendEmail(String to, String subject, String body) async {
  const sendGridApiKey = 'YOUR_SENDGRID_API_KEY'; // replace with your key
  final url = Uri.parse('https://api.sendgrid.com/v3/mail/send');

  final payload = {
    "personalizations": [
      {"to": [{"email": to}], "subject": subject}
    ],
    "from": {"email": "contact@yesfun.net", "name": "YesFun"},
    "content": [
      {"type": "text/plain", "value": body}
    ]
  };

  final response = await http.post(url,
      headers: {
        'Authorization': 'Bearer $sendGridApiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload));

  return response.statusCode == 202;
}
