import 'package:postgres/postgres.dart';

import '../../config/app_config.dart';

class PostgresDatabase {
  final Pool _pool;

  PostgresDatabase(AppConfig config)
    : _pool = Pool.withEndpoints(
        [
          Endpoint(
            host: config.postgresHost,
            port: config.postgresPort,
            database: config.postgresDatabase,
            username: config.postgresUsername,
            password: config.postgresPassword,
          ),
        ],
        settings: PoolSettings(
          maxConnectionCount: 5,
          connectTimeout: Duration(seconds: 10),
          queryTimeout: Duration(seconds: 30),
          sslMode: SslMode.disable,
          applicationName: 'backend_docker_api',
        ),
      );

  // Acceder al pool desde los repositorios.
  Pool get pool => _pool;

  // Comprobar la conexión con PostgreSQL.
  Future<void> connect() async {
    await _pool.execute('SELECT 1');
  }

  // Cerrar el conjunto de conexiones.
  Future<void> close() async {
    await _pool.close();
  }
}
