import 'dart:io';

import 'package:shelf/shelf_io.dart' as shelf_io;

import 'application.dart';
import 'config/app_config.dart';

import 'database/postgres/postgres_database.dart';

import 'repositories/users_repository.dart';

import 'services/users_service.dart';


// ===================================
// INFRAESTRUCTURA DE LA APLICACIÓN
// ===================================

class _DatabaseRuntime {
  final PostgresDatabase postgres;

  _DatabaseRuntime(AppConfig config)
      : postgres = PostgresDatabase(config);

  Future<void>? _connectionAttempt;

  bool _postgresConnected = false;

  // Abrir las conexiones una sola vez.
  Future<void> connect() async {
    if (_postgresConnected) {
      return;
    }

    final currentAttempt = _connectionAttempt;

    if (currentAttempt != null) {
      await currentAttempt;
      return;
    }

    final attempt = _connectDatabases();
    _connectionAttempt = attempt;

    try {
      await attempt;
    } catch (_) {
      _connectionAttempt = null;
      rethrow;
    }
  }

  Future<void> _connectDatabases() async {
    try {
      stdout.writeln('Conectando con PostgreSQL...');

      await postgres.connect();
      _postgresConnected = true;

      stdout.writeln('PostgreSQL conectado.');

    } catch (_) {
      await close();
      rethrow;
    }
  }

  // Cerrar las conexiones.
  Future<void> close() async {
    if (_postgresConnected) {
      _postgresConnected = false;
      await postgres.close();
    }
  }
}


// Instancia compartida durante la vida del proceso Dart.
final _runtime = _DatabaseRuntime(
  AppConfig.fromEnvironment(),
);

HttpServer? _activeServer;
bool _shutdownRegistered = false;
bool _shuttingDown = false;


// ===================================
// CIERRE DEL SERVIDOR
// ===================================

void _registerShutdownHandler() {
  if (_shutdownRegistered) return;

  _shutdownRegistered = true;

  ProcessSignal.sigterm.watch().listen((_) async {
    if (_shuttingDown) return;

    _shuttingDown = true;

    stdout.writeln('\nDeteniendo API...');

    try {
      await _activeServer?.close(force: true);
      await _runtime.close();

      stdout.writeln('Conexiones cerradas correctamente.');

    } catch (error) {
      stderr.writeln('Error cerrando la aplicación: $error');
    }

    exit(0);
  });
}


// ===================================
// INICIAR SERVIDOR
// ===================================

Future<HttpServer> startServer() async {
  _registerShutdownHandler();

  final rawPort = Platform.environment['PORT'] ?? '8080';
  final port = int.tryParse(rawPort);

  if (port == null || port < 1 || port > 65535) {
    throw FormatException('Puerto no válido: $rawPort');
  }

  // Inicializar las bases de datos.
  await _runtime.connect();

  // Crear repositorios.
  final usersRepository = UsersRepository(
    _runtime.postgres,
  );

  // Crear servicios.
  final usersService = UsersService(
    usersRepository,
  );

  // Construir el handler.
  final handler = createHandler(
    usersService: usersService
  );

  // Iniciar servidor HTTP.
  final server = await shelf_io.serve(
    handler,
    InternetAddress.anyIPv4,
    port,
  );

  _activeServer = server;

  server.autoCompress = true;

  stdout.writeln(
    'API escuchando en ${server.address.address}:${server.port}',
  );

  return server;
}