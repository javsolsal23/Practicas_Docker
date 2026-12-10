import '../models/user.dart';
import '../repositories/users_repository.dart';

class UsersService {
  final UsersRepository _repository;

  UsersService(this._repository);

  // Obtener todos los usuarios.
  Future<List<User>> getAllUsers() {
    return _repository.findAll();
  }

  // Obtener un usuario por identificador.
  Future<User?> getUserById(int id) {
    _validateId(id);
    return _repository.findById(id);
  }

  // Crear un usuario.
  Future<User> createUser({required String name, required String email}) async {
    final cleanName = _validateName(name);
    final cleanEmail = _validateEmail(email);

    return _repository.create(name: cleanName, email: cleanEmail);
  }

  // Actualizar un usuario.
  Future<User?> updateUser({
    required int id,
    required String name,
    required String email,
  }) async {
    _validateId(id);

    final cleanName = _validateName(name);
    final cleanEmail = _validateEmail(email);

    return _repository.update(id: id, name: cleanName, email: cleanEmail);
  }

  // Validar el identificador.
  void _validateId(int id) {
    if (id <= 0) {
      throw ArgumentError('El identificador debe ser un número positivo.');
    }
  }

  // Validar y normalizar el nombre.
  String _validateName(String name) {
    final cleanName = name.trim();

    if (cleanName.isEmpty) {
      throw ArgumentError('El nombre es obligatorio.');
    }

    if (cleanName.length > 100) {
      throw ArgumentError('El nombre no puede superar los 100 caracteres.');
    }

    return cleanName;
  }

  // Validar y normalizar el correo electrónico.
  String _validateEmail(String email) {
    final cleanEmail = email.trim().toLowerCase();

    if (cleanEmail.isEmpty) {
      throw ArgumentError('El correo es obligatorio.');
    }

    if (cleanEmail.length > 150) {
      throw ArgumentError('El correo no puede superar los 150 caracteres.');
    }

    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailPattern.hasMatch(cleanEmail)) {
      throw ArgumentError('El correo electrónico no es válido.');
    }

    return cleanEmail;
  }
}
