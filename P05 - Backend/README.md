# El primer paso es modificar los archivos de config
Los archivos de la carpeta config tienen las variables de entorno secretas que se pasan como configuración para levantar los servicios
Hay que haver una copia de los archivos, quitarles el .example y poner valor a las variables de cada servicio.


# Ejecutar el entorno de desarrollo con el usuario local y en modo dettached
LOCAL_UID="$(id -u)" \
LOCAL_GID="$(id -g)" \
docker compose -f compose.dev.yml up -d


# Para mostrar por pantalla los logs del contenedor de la api
docker compose -f compose.dev.yml logs -f api

# Acceso a la base de datos
Cuando ambos servicios estén preparados, tendrás:

pgAdmin 4

PostgreSQL
http://localhost:5050


# Detener los servicios
docker compose -f compose.dev.yml down


# Detener todos los servicios y borrarlo todo
docker compose -f compose.dev.yml down -v --rmi all --remove-orphans