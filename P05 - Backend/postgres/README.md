Estamos construyendo una imagen derivada de PostgreSQL.

La imagen oficial ya incorpora un ENTRYPOINT llamado docker-entrypoint.sh.

Este mecanismo realiza varias operaciones:
1. Comprueba si existe una base de datos inicializada.
2. Si no existe, ejecuta initdb.
3. Crea el usuario administrador y la base de datos configurados.
4. Ejecuta los scripts de /docker-entrypoint-initdb.d/.
5. Arranca el servidor PostgreSQL.
No vamos a sobrescribir el ENTRYPOINT original. Únicamente añadimos nuestros scripts de inicialización.

La documentación oficial confirma que admite archivos .sql, .sql.gz y .sh, y que los procesa en orden alfabético.

Una particularidad fundamental: los scripts solamente se ejecutan cuando el directorio de datos está vacío. Si posteriormente modificamos un SQL y arrancamos nuevamente el contenedor, PostgreSQL no volverá a ejecutar ese script.