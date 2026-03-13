# Weather AI Agent with Genkit in Dart

This project exposes a weather API endpoint backed by a Genkit flow and a weather tool.

## What it does

- Runs an HTTP server on port `8080`
- Exposes `GET /getWeather?city=<prompt>`
- Uses Genkit + Gemini to interpret user input
- Calls WeatherAPI for current weather data

## Project files

- `bin/app.dart` - Shelf server and `/getWeather` route
- `lib/flows.dart` - Genkit `weatherFlow` and `weatherTool`
- `lib/tools.dart` - WeatherAPI HTTP client
- `Dockerfile` - multi-stage container build

## Prerequisites

- Dart SDK `^3.10.1`
- Node.js + npm (for Genkit CLI)
- Docker (optional, for local testing)
- Google Cloud CLI (`gcloud`, optional for Cloud Run)

Install Genkit CLI:

```powershell
npm install -g genkit-cli
```

## Environment variables

Set these in your shell before running:

- `GEMINI_API_KEY`
- `WEATHER_API_KEY`

PowerShell example:

```powershell
$env:GEMINI_API_KEY="your_gemini_api_key"
$env:WEATHER_API_KEY="your_weather_api_key"
```


## Packages get
```powershell
dart pub get

```


## Run with Genkit Developer UI

```powershell
genkit start -- dart run lib/flows.dart 
```


## Run Self-Server locally

```powershell
dart run bin/app.dart
```

Server URL:

- `http://localhost:8080`

Test endpoint:

```powershell
curl "http://localhost:8080/getWeather?city=Delhi"
```

You can also pass latitude/longitude:

```powershell
curl "http://localhost:8080/getWeather?city=28.61,77.21"
```

Then open:

- Developer UI: `http://localhost:4000`

## Docker

Build image:

```powershell
docker build -t weather_agent_genkit_with_dart .
```

Run container:

```powershell
docker run --rm -p 8080:8080 -e GEMINI_API_KEY="your_gemini_api_key" -e WEATHER_API_KEY="your_weather_api_key" -e GENKIT_REFLECTION_PORT="4500" weather_agent_genkit_with_dart
```

Test:

```powershell
curl "http://localhost:8080/getWeather?city=Lucknow"
```

## Deploy to Google Cloud Run

Replace placeholders:

- `PROJECT_ID`
- `REGION` (example: `us-central1`)
- `REPO` (Artifact Registry repo name)
- `SERVICE` (Cloud Run service name)

Authenticate and select project:

```powershell
gcloud auth login
gcloud config set project PROJECT_ID
```

Create Artifact Registry repository (one-time):

```powershell
gcloud artifacts repositories create REPO --repository-format=docker --location=REGION --description="Weather AI agent"
```

Configure Docker auth:

```powershell
gcloud auth configure-docker REGION-docker.pkg.dev
```

Deploy service:

```powershell
gcloud run deploy SERVICE --image REGION-docker.pkg.dev/PROJECT_ID/REPO/weather-agent:latest --region REGION --allow-unauthenticated --set-env-vars GEMINI_API_KEY=your_gemini_api_key,WEATHER_API_KEY=your_weather_api_key,GENKIT_REFLECTION_PORT=4500
```

## Troubleshooting

### Port bind error (`errno = 10013`)

If reflection port is blocked, set another port:

```powershell
$env:GENKIT_REFLECTION_PORT="4500"
```

Then rerun Genkit.

### Docker compile errors referencing host cache paths

If Docker picks up host artifacts, add a `.dockerignore` with at least:

```text
.dart_tool
build
.git
```

Rebuild the image after that.

## Security notes

- Commit `Dockerfile`, but never commit secrets.
- Do not hardcode API keys in code or Dockerfile.
- Prefer Secret Manager / Cloud Run secrets in production.
