# hs-decide-1-flash Decision-Server (CPU, transformers engine)
# Baut den offiziellen Server aus dem HF-Repo und served POST /v1/systemone.
FROM python:3.12-slim

ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=/cache

# git nur zum Klonen des HF-Repos (LFS-Dateien ueberspringen, wir brauchen nur serving/)
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 1) torch als CPU-Wheel (kein CUDA-Ballast, spart ~2 GB gegenueber PyPI-Torch)
RUN pip install --index-url https://download.pytorch.org/whl/cpu "torch>=2.6"

# 2) offizielles serving-Paket direkt aus dem HF-Repo (+ [server]: fastapi, uvicorn)
RUN GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 \
      https://huggingface.co/hindsight-ai/hs-decide-1-flash /tmp/repo \
    && pip install "/tmp/repo/serving[server]" \
    && rm -rf /tmp/repo

# Modell-Gewichte laedt der Server beim ersten Start selbst aus dem Hub
# (Revision per --revision steuerbar, z.B. 1127). Cache bitte als Volume mounten.
VOLUME ["/cache"]

EXPOSE 8001

CMD ["hindsight-decision", "serve", "hindsight-ai/hs-decide-1-flash", \
     "--engine", "transformers", "--host", "0.0.0.0", "--port", "8001"]
