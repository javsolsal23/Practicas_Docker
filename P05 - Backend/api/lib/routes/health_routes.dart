import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../utils/json_response.dart';

void registerHealthRoutes(Router router) {

  // Comprobar el estado de la API.
  router.get('/api/health', (Request request) {

    return jsonResponse({
      'status': 'ok',
      'service': 'backend-docker-api',
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });
  });

  // Mensaje de bienvenida.
  router.get('/api/hello', (Request request) {

    return jsonResponse({
      'message': 'Hola desde nuestra API REST en Dart',
      'framework': 'Shelf',
    });
  });

  // Mensaje de despedida.
  router.get('/api/bye', (Request request) {

    return jsonResponse({
      'message': 'Adiós desde nuestra API REST en Dart',
      'framework': 'Shelf',
    });
  });
}