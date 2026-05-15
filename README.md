# Hermes 3 on Docker — Quick Deploy

Production-ready Docker stack for running **NousResearch Hermes 3** locally via Ollama with Open WebUI chat frontend.

## Stack

| Component | Purpose | Port |
|-----------|---------|------|
| Ollama | LLM inference server | 11434 |
| Open WebUI | Web chat interface | 3000 |
| Model-init | Auto-pulls Hermes 3 on first boot | — |

## Prerequisites

- Docker Desktop (Windows/macOS) or Docker Engine + Compose (Linux)
- Disk: ~5 GB (8B model) / ~40 GB (70B) / ~230 GB (405B)
- RAM: 16 GB minimum (8B), 64 GB (70B), 256 GB (405B)
- GPU (optional but recommended): NVIDIA with CUDA — uncomment GPU block in `docker-compose.yml`

## Install (One Command)

```powershell
cd C:\Hermes
powershell -ExecutionPolicy Bypass -File setup.ps1
```

Or manually:

```bash
docker compose up -d
docker exec hermes-ollama ollama pull hermes3:latest
```

## Access

- **Chat UI:** http://localhost:3000 (first user becomes admin)
- **API:** http://localhost:11434/api/generate

## API Usage Example

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "hermes3:latest",
  "prompt": "Explain quantum entanglement in 2 lines."
}'
```

## Update to Latest

```bash
docker compose pull
docker compose up -d
docker exec hermes-ollama ollama pull hermes3:latest
```

## Switch Model Size

```bash
# 8B (default, fast)
docker exec hermes-ollama ollama pull hermes3:8b

# 70B (best quality, needs GPU)
docker exec hermes-ollama ollama pull hermes3:70b

# 405B (frontier, needs cluster)
docker exec hermes-ollama ollama pull hermes3:405b
```

## Troubleshooting

| Issue | Fix |
|-------|-----|
| Port 3000 in use | Change `3000:8080` to `3001:8080` in compose file |
| Model pull stuck | `docker compose logs -f model-init` to inspect |
| GPU not detected | Install NVIDIA Container Toolkit + uncomment GPU block |
| Out of memory | Use smaller model (`hermes3:8b`) |

## Backup

```bash
docker run --rm -v hermes_ollama_data:/data -v ${PWD}:/backup alpine \
  tar czf /backup/hermes-models-backup.tar.gz /data
```

## Uninstall

```bash
docker compose down -v   # removes containers + volumes
```
