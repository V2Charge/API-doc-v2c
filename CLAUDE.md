# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This repository contains the OpenAPI 3.1.0 specification for the V2C Thirdparty API (EV charger remote control/management), plus the tooling to build interactive HTML documentation using Redocly CLI.

## Commands

**Preview (live dev server):**
```bash
npm run preview
# or: npx @redocly/cli preview-docs openapi.yaml
```

**Build (generate index.html):**
```bash
npx @redocly/cli build-docs openapi.yaml -t template.hbs -o index.html
```

Use `npm run build` (runs `build.sh`): it builds with the custom template, replaces the CDN `redoc.standalone.js` with the local `redoc.js` and removes the Redocly wrapper `<div>`.

## Deployment

Pushing to `main` deploys https://api.v2charge.com automatically (proj-deploy on servidor-4 polls GitHub every 2 minutes, builds the `Dockerfile`, which runs `build.sh`, and rolls back if the healthcheck fails). `docker-compose.yml`, `Dockerfile` and `nginx.conf` are the production setup: keep the Traefik labels and the external `web` network as they are.

## Architecture

- **`openapi.yaml`** — The single source of truth. All API endpoints, schemas, parameters, security definitions, and inline `x-codeSamples` live here. This is the only file to edit when updating API documentation.
- **`template.hbs`** — Handlebars HTML template used by Redocly to wrap the generated Redoc output. Contains the page `<head>`, metadata, the fixed header, the hero (with links to v2charge.com and the API/MCP integrations page) and the footer. Uses `{{{redocHead}}}` and `{{{redocHTML}}}` placeholders. The header is 64 px high: keep `scrollYOffset` in `redocly.yaml` in sync.
- **`redoc.js`** — Custom local build of the Redoc standalone JS bundle. Replaces the CDN-hosted `redoc.standalone.js` in the output `index.html`.
- **`redocly.yaml`** — Redocly configuration: names the API `v2c_api`, enables cURL code samples only, skips optional parameters in generated samples, and sets the Redoc theme (V2C black & white, Montserrat, JetBrains Mono for code).
- **`index.html`** — The build artifact (generated file). Do not edit manually; it is overwritten on each build.

## API Structure

The `openapi.yaml` is organized into these tag groups:
- **Device Control & Configuration** — POST actions (start/stop charge, set parameters)
- **Device Status & Data Retrieval** — GET queries for device state
- **RFID Management** — RFID card registration/removal
- **Charging Statistics** — Session and aggregated charge history
- **Advanced Power Profiles** — Solar mode and custom power profiles
- **Firmware Management** — Firmware version queries
- **Pairing Management** — Device pairing for the user account

Authentication is via a custom `apikey` header (Bearer Token). The base server is `https://v2c.cloud/kong/v2c_service/`.
