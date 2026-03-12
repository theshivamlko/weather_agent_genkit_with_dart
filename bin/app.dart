import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:my_genkit_app/flows.dart';


void main() async {

  final router = Router();

  router.get('/getWeather', (Request request) async {
    final city = request.url.queryParameters['city']?.trim();


    if (city == null) {
      return Response.badRequest(
        body:
            'Expected query parameter: /getWeather?city=London or /getWeather?location=12.97,77.59',
      );
    }
    final result = await weatherFlow(city);
    return Response.ok(result, headers: {'content-type': 'text/plain'});
  });

  // 5. Create a handler pipeline (e.g., adding logging)
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(router.call);

  // 6. Start the server
  final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);
  print('Server running on http://localhost:${server.port}');
}
