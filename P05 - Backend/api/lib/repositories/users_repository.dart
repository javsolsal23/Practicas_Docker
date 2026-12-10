import 'package:postgres/postgres.dart';

import '../database/postgres/postgres_database.dart';
import '../models/user.dart';

class UsersRepository {
  final PostgresDatabase _database;

  UsersRepository(this._database);

  // Obtener todos los usuarios.
  Future<List<User>> findAll() async {
    final result = await _database.pool.execute('''
      SELECT id, name, email, created_at
      FROM public.users
      ORDER BY id
      ''');

    return [for (final row in result) User.fromMap(row.toColumnMap())];
  }

  // Buscar un usuario por identificador.
  Future<User?> findById(int id) async {
    final result = await _database.pool.execute(
      Sql.named('''
        SELECT id, name, email, created_at
        FROM public.users
        WHERE id = @id
        '''),
      parameters: {'id': id},
    );

    if (result.isEmpty) {
      return null;
    }

    return User.fromMap(result.first.toColumnMap());
  }

  // Crear un usuario.
  Future<User> create({required String name, required String email}) async {
    final result = await _database.pool.execute(
      Sql.named('''
        INSERT INTO public.users (name, email)
        VALUES (@name, @email)
        RETURNING id, name, email, created_at
        '''),
      parameters: {'name': name, 'email': email},
    );

    return User.fromMap(result.first.toColumnMap());
  }

  // Actualizar un usuario.
  Future<User?> update({
    required int id,
    required String name,
    required String email,
  }) async {
    final result = await _database.pool.execute(
      Sql.named('''
        UPDATE public.users
        SET name = @name,
            email = @email
        WHERE id = @id
        RETURNING id, name, email, created_at
        '''),
      parameters: {'id': id, 'name': name, 'email': email},
    );

    if (result.isEmpty) {
      return null;
    }

    return User.fromMap(result.first.toColumnMap());
  }
}
