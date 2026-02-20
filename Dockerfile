# --- ETAPA 1: Dependencias y Build ---
FROM node:20-alpine AS build

WORKDIR /usr/src/app

COPY package*.json ./
RUN npm install

COPY . .
RUN npx prisma generate
RUN npm run build

# --- ETAPA 2: Desarrollo (Esta es la que faltaba) ---
FROM node:20-alpine AS development

WORKDIR /usr/src/app

# Copiamos node_modules y prisma desde la etapa anterior
COPY --from=build /usr/src/app/node_modules ./node_modules
COPY --from=build /usr/src/app/prisma ./prisma
COPY --from=build /usr/src/app/package*.json ./
COPY entrypoint.sh ./

RUN chmod +x entrypoint.sh

ENTRYPOINT ["./entrypoint.sh"]
# En desarrollo, el comando por defecto será start:dev
CMD ["npm", "run", "start:dev"]

# --- ETAPA 3: Producción (Ligera) ---
FROM node:20-alpine AS production

WORKDIR /usr/src/app

COPY --from=build /usr/src/app/node_modules ./node_modules
COPY --from=build /usr/src/app/dist ./dist
COPY --from=build /usr/src/app/package*.json ./
COPY --from=build /usr/src/app/prisma ./prisma
COPY entrypoint.sh ./

RUN chmod +x entrypoint.sh

ENTRYPOINT ["./entrypoint.sh"]
CMD ["node", "dist/main"]
# --- ETAPA DE CONSTRUCCIÓN ---
# FROM node:20-alpine AS build

# WORKDIR /usr/src/app

# COPY package*.json ./
# # Instalamos todas las dependencias para poder buildear
# RUN npm install

# COPY . .
# # Generar cliente de Prisma (si lo usas) y construir el proyecto
# RUN npx prisma generate
# RUN npm run build

# # --- ETAPA DE PRODUCCIÓN / DESARROLLO ---
# FROM node:20-alpine

# # Definimos el directorio de trabajo PRIMERO
# WORKDIR /usr/src/app

# # Copiamos el entrypoint y damos permisos
# COPY entrypoint.sh ./
# RUN chmod +x entrypoint.sh

# # Copiamos lo esencial desde la etapa de build
# COPY --from=build /usr/src/app/node_modules ./node_modules
# COPY --from=build /usr/src/app/dist ./dist
# COPY --from=build /usr/src/app/package*.json ./
# COPY --from=build /usr/src/app/prisma ./prisma

# EXPOSE 3000

# # El ENTRYPOINT siempre se ejecuta
# ENTRYPOINT ["./entrypoint.sh"]

# # El CMD actúa como argumento del ENTRYPOINT (útil para el modo watch en Compose)
# CMD ["node", "dist/main"]