#!/bin/bash
set -e

./node_modules/.bin/redocly build-docs openapi.yaml -t template.hbs -o index.html

sed -i 's|https://cdn.redocly.com/redoc/v2.5.0/bundles/redoc.standalone.js|redoc.js|g' index.html

sed -i 's|<div[^>]*><a[^>]*href="https://redocly\.com/redoc/"[^>]*>API docs by Redocly</a></div>||g' index.html

echo "✓ index.html generado"
