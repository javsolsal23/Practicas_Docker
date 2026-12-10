-- Obtener las credenciales de las variables de entorno.
\getenv app_user POSTGRES_APP_USER
\getenv app_password POSTGRES_APP_PASSWORD

-- Crear el usuario de la aplicación.
SELECT format(
    'CREATE ROLE %I WITH LOGIN PASSWORD %L',
    :'app_user',
    :'app_password'
)
\gexec