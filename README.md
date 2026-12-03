# hs-decide-server

Serves Hindsights Decision Model `hs-decide-1-flash` (0,8B) auf CPU —
der offizielle `hindsight-decision`-Server aus dem HF-Repo, verpackt als
Docker-Image. Endpunkt: `POST /v1/systemone` (System-One-Format).

## Pipeline

1. Push auf `main` triggert GitHub Actions.
2. Actions baut das Image (torch CPU + serving-Paket aus dem HF-Repo).
3. Actions startet den Container und macht einen echten Smoke-Test:
   `POST /v1/systemone` mit einer noul-Frage muss mit Wahrscheinlichkeit
   antworten. Erst bei Erfolg wird gepusht.
4. Image landet auf `ghcr.io/mexord/hs-decide-server` (latest + sha-Tag).

## Deploy auf Unraid

Compose-Projekt aus `docker-compose.yml` anlegen, Umgebungsvariable
`DECISION_API_KEY` setzen. Der erste Start laedt die Modell-Gewichte
(~1,6 GB) in `/mnt/user/appdata/hs-decide/hf-cache` — danach offline.

## Anbindung an Hindsight (Env am Hindsight-Container)

```
HINDSIGHT_API_DECISION_MODEL_PROVIDER=hindsight
HINDSIGHT_API_DECISION_MODEL_BASE_URL=http://192.168.1.4:8001
HINDSIGHT_API_DECISION_MODEL_API_KEY=<DECISION_API_KEY>
HINDSIGHT_API_DECISION_MODEL_MAX_REQUEST_TOKENS=8000
```

**Vision NICHT einschalten** (HINDSIGHT_API_DECISION_MODEL_VISION nicht setzen):
die Transformers/CPU-Route des offiziellen Pakets liest Text-only — Bild-Anfragen
werden serverseitig abgelehnt (TEXT_ONLY im server.py, nicht konfigurierbar).
Hindsight wuerde sonst Bilder schicken und Fehler zurueckbekommen. Vision via
selbst-host braucht vLLM/GPU; Alternativen: Hindsight Inference Cloud
(hs-decide-1-flash-mm) oder text-only lassen.
