# Imagen oficial de PostgreSQL 18
FROM postgres:18.7-bookworm

# Incorporar los scripts comunes
COPY init/common/ /docker-entrypoint-initdb.d/

# Incorporar los datos de demostración de desarrollo
COPY init/dev/ /docker-entrypoint-initdb.d/