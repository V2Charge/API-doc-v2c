# Imagen de producción de https://api.v2charge.com
# El servidor la construye en cada push a main (proj-deploy en servidor-4):
# genera index.html desde openapi.yaml y lo sirve con nginx.

FROM node:22-alpine AS build
WORKDIR /src
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .
RUN sh build.sh

FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/index.html /src/redoc.js /src/openapi.yaml /usr/share/nginx/html/
COPY --from=build /src/assets /usr/share/nginx/html/assets
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1
