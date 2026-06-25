#!/usr/bin/env bash
# localragllm (Project 3/3): put a local LLM online so localragindexer can run offline.
#
#   ./setup.sh                 # default model: qwen2.5:7b (higher quality, needs ~8GB RAM)
#   ./setup.sh llama3.2:3b     # smaller model (lower quality, runs on ~4GB RAM)
#
# No model weights live in this repo — this script downloads the one you pick.
set -euo pipefail

MODEL="${1:-qwen2.5:7b}"     # the chat model the indexer will talk to
EMBED="nomic-embed-text"     # local embeddings (small, ~270MB)

# 1. install Ollama if it's missing
if ! command -v ollama >/dev/null 2>&1; then
  echo "== Ollama not found — installing =="
  if command -v brew >/dev/null 2>&1; then
    brew install ollama
  else
    echo "Please install Ollama from https://ollama.com/download then re-run this script."
    exit 1
  fi
fi

# 2. start the Ollama server if it isn't already running
if ! curl -sf http://localhost:11434/api/version >/dev/null 2>&1; then
  echo "== starting Ollama server =="
  nohup ollama serve >/tmp/ollama.log 2>&1 &
  until curl -sf http://localhost:11434/api/version >/dev/null 2>&1; do sleep 1; done
fi

# 3. download the chat model + the embedding model
echo "== pulling chat model: $MODEL (this can be a few GB) =="
ollama pull "$MODEL"
echo "== pulling embedding model: $EMBED =="
ollama pull "$EMBED"

cat <<DONE

Local LLM is ONLINE at  http://localhost:11434/v1  (OpenAI-compatible)
  chat model:        $MODEL
  embedding model:   $EMBED

Next: enable it in localragindexer (Project 2) ->
  open its rag.py config block and switch  PROVIDER = "openai"  to  PROVIDER = "local",
  set  LOCAL_MODEL = "$MODEL", then rebuild the index once:  python index_corpus.py
DONE
