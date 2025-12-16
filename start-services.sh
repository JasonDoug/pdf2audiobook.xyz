#!/bin/bash
# Start all services locally for testing

echo "Starting PDF Processor on port 9081..."
cd pdf-processor
if [ -d ".venv" ]; then
    source .venv/bin/activate
fi
functions-framework --target=extract_pdf --port=9091 &
PDF_PID=$!
cd ..

echo "Starting TTS Service on port 9093..."
cd tts-service
if [ -d ".venv" ]; then
    source .venv/bin/activate
fi
export GOOGLE_APPLICATION_CREDENTIALS="/home/jason/Projects/pdf2audiobook.xyz/pdf2audiobook-477309-17cc6669f6ac.json"
functions-framework --target=synthesize_text --port=9093 &
TTS_PID=$!
cd ..

echo "Starting Orchestrator on port 9090..."
cd orchestrator
if [ -d ".venv" ]; then
    source .venv/bin/activate
fi
export PDF_PROCESSOR_URL="http://localhost:9091"
export TTS_SERVICE_URL="http://localhost:9093"
functions-framework --target=orchestrate --port=9090 &
ORCH_PID=$!
cd ..

echo "All services started."
echo "Orchestrator available at: http://localhost:9090"
echo "Press Ctrl+C to stop."

trap "kill $PDF_PID $TTS_PID $ORCH_PID" SIGINT
wait
