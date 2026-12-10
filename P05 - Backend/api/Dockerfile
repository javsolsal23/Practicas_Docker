
# Imagen oficial de Dart
FROM dart:3.14.2-sdk

# Directorio de trabajo
WORKDIR /app

# Caché de paquetes Dart
ENV PUB_CACHE=/opt/dart-pub-cache

# Preparar directorios para los volúmenes.
# El usuario de la API podrá escribir en ellos.
RUN mkdir -p /app/.dart_tool /opt/dart-pub-cache \
    && chmod 1777 /app/.dart_tool /opt/dart-pub-cache

# Copiar el código fuente
COPY . .

# Puerto de la API
EXPOSE 8080

# Supervisor de desarrollo
CMD ["dart", "bin/dev.dart"]
