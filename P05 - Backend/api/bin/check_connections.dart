import 'dart:io';

import '../lib/config/app_config.dart';
import '../lib/database/postgres/postgres_database.dart';

Future<void> main() async {
  PostgresDatabase? postgres;

  try {
    // Leer la configuración.
    final config = AppConfig.fromEnvironment();

    // Crear los objetos de conexión.
    postgres = PostgresDatabase(config);

    // ===================================
    // POSTGRESQL
    // ===================================

    stdout.writeln('Conectando con PostgreSQL...');

    await postgres.connect();

    final result = await postgres.pool.execute(
      'SELECT current_database() AS database, '
      'current_user AS username',
    );

    final row = result.first.toColumnMap();

    stdout.writeln('PostgreSQL conectado correctamente.');
    stdout.writeln('Base de datos: ${row['database']}');
    stdout.writeln('Usuario: ${row['username']}');


    stdout.writeln('\nConexion comprobadas correctamente.');

  } catch (error, stackTrace) {
    stderr.writeln('\nError al comprobar las conexiones:');
    stderr.writeln(error);
    stderr.writeln(stackTrace);

    exitCode = 1;

  } finally {
    // Cerrar PostgreSQL.
    if (postgres != null) {
      try {
        await postgres.close();
        stdout.writeln('Conexiones PostgreSQL cerradas.');
      } catch (error) {
        stderr.writeln('Error cerrando PostgreSQL: $error');
        exitCode = 1;
      }
    }
  }
}