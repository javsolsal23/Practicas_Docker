import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import '../services/elementos_service.dart';
import '../utils/json_response.dart';


// ===================================
// REGISTRO DE RUTAS
// ===================================

void registerElementoRoutes(
  Router router,
  ElementosService service,
) {

  // ---------------------------------
  // GET /api/elementos
  // Obtener todos los elementos.
  // ---------------------------------

  router.get('/api/elementos', (Request request) async {
    try {
      final elementos = await service.getAllElementos();

      return jsonResponse({
        'total': elementos.length,
        'data': elementos.map((e) => e.toJson()).toList(),
      });

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // GET /api/elementos/:id
  // Obtener un elemento por ID.
  // ---------------------------------

  router.get('/api/elementos/<id>', (
    Request request,
    String id,
  ) async {
    final elementoId = int.tryParse(id);

    if (elementoId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    try {
      final elemento =
          await service.getElementoById(elementoId);

      if (elemento == null) {
        return jsonResponse(
          {'error': 'Elemento no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': elemento.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // POST /api/elementos
  // Crear un elemento.
  // ---------------------------------

  router.post('/api/elementos', (Request request) async {
    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;
    final nombre = body['nombre'];

    if (nombre is! String) {
      return jsonResponse(
        {'error': 'El campo nombre es obligatorio.'},
        statusCode: 400,
      );
    }

    try {
      final elemento = await service.createElemento(
        nombre: nombre,
      );

      return jsonResponse(
        {'data': elemento.toJson()},
        statusCode: 201,
        headers: {
          'location': '/api/elementos/${elemento.id}',
        },
      );

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });


  // ---------------------------------
  // PUT /api/elementos/:id
  // Actualizar un elemento.
  // ---------------------------------

  router.put('/api/elementos/<id>', (
    Request request,
    String id,
  ) async {
    final elementoId = int.tryParse(id);

    if (elementoId == null) {
      return jsonResponse(
        {'error': 'El identificador no es válido.'},
        statusCode: 400,
      );
    }

    final parsed = await _readJsonBody(request);

    if (parsed.errorResponse != null) {
      return parsed.errorResponse!;
    }

    final body = parsed.data!;
    final nombre = body['nombre'];

    if (nombre is! String) {
      return jsonResponse(
        {'error': 'El campo nombre es obligatorio.'},
        statusCode: 400,
      );
    }

    try {
      final elemento = await service.updateElemento(
        id: elementoId,
        nombre: nombre,
      );

      if (elemento == null) {
        return jsonResponse(
          {'error': 'Elemento no encontrado.'},
          statusCode: 404,
        );
      }

      return jsonResponse({
        'data': elemento.toJson(),
      });

    } on ArgumentError catch (error) {
      return jsonResponse(
        {'error': error.message.toString()},
        statusCode: 400,
      );

    } catch (error) {
      return _handleError(error);
    }
  });
}


// ===================================
// VALIDACIÓN DEL CUERPO JSON
// ===================================

class _JsonBodyResult {
  final Map<String, dynamic>? data;
  final Response? errorResponse;

  const _JsonBodyResult.success(this.data)
      : errorResponse = null;

  const _JsonBodyResult.failure(this.errorResponse)
      : data = null;
}

Future<_JsonBodyResult> _readJsonBody(
  Request request,
) async {

  final contentType = request.headers['content-type'] ?? '';

  if (!contentType.toLowerCase().contains('application/json')) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se requiere Content-Type application/json.'},
        statusCode: 415,
      ),
    );
  }

  dynamic decoded;

  try {
    decoded = jsonDecode(await request.readAsString());

  } on FormatException {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'El cuerpo no contiene JSON válido.'},
        statusCode: 400,
      ),
    );
  }

  if (decoded is! Map<String, dynamic>) {
    return _JsonBodyResult.failure(
      jsonResponse(
        {'error': 'Se esperaba un objeto JSON.'},
        statusCode: 400,
      ),
    );
  }

  return _JsonBodyResult.success(decoded);
}


// ===================================
// GESTIÓN DE ERRORES
// ===================================

Response _handleError(Object error) {
  stderr.writeln(
    'Error en ElementosRepository/ElementosService: $error',
  );

  // Nombre duplicado.
  if (error is ServerException && error.code == '23505') {
    return jsonResponse(
      {'error': 'Ya existe un elemento con ese nombre.'},
      statusCode: 409,
    );
  }

  // Error interno.
  return jsonResponse(
    {'error': 'Error interno del servidor.'},
    statusCode: 500,
  );
}