
  Las responsabilidades serán:
- UsersRepository: operaciones SQL sobre public.users.
- UsersService: validación y lógica de usuarios.

Aquí vamos a establecer una diferencia fundamental: los repositorios ejecutan operaciones sobre las bases de datos; los servicios deciden qué operaciones se pueden realizar y qué validaciones deben cumplirse.