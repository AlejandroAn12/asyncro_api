#!/bin/sh

# Esperar a que la base de datos esté lista
echo "Esperando a que la base de datos esté lista..."

# Ejecutar migraciones de Prisma
echo "Aplicando migraciones..."
npx prisma migrate deploy

# Generar el cliente de Prisma
npx prisma generate

# Iniciar la aplicación usando el comando pasado por el CMD de Docker
echo "Iniciando la aplicación con comando: $@"
exec "$@"