#!/bin/sh
# Genera index.html a partir de openapi.yaml + template.hbs + redocly.yaml.
# Lo ejecuta también el servidor en cada despliegue (Dockerfile), así que basta con
# hacer push de openapi.yaml a main: no hace falta subir el index.html regenerado.
set -e

./node_modules/.bin/redocly build-docs openapi.yaml -t template.hbs -o index.html

# Redoc local en lugar del CDN, sea cual sea la versión que use Redocly
sed -i 's|https://cdn.redocly.com/redoc/v[0-9.]*/bundles/redoc.standalone.js|redoc.js|g' index.html

sed -i 's|<div[^>]*><a[^>]*href="https://redocly\.com/redoc/"[^>]*>API docs by Redocly</a></div>||g' index.html

if grep -q 'cdn.redocly.com' index.html; then
  echo "✗ index.html sigue apuntando al CDN de Redocly: revisa build.sh" >&2
  exit 1
fi

echo "✓ index.html generado"
