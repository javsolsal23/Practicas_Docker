Archivos de configuración, archivos de secretos:

# Comprobar permisos:
ls -la config/

# Que aparezcan en el .gitignore

# Cambiarles permisos:
sudo chmod 600 config/.env.dev


 # Crear los archivos de configuración
cp config/.env.postgres.example config/.env.postgres.dev
cp config/.env.mongo.dev.example config/.env.mongo.dev