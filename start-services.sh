#!/bin/bash
# Start all services locally for testing

echo "Starting PDF Processor on port 9201..."
cd pdf-processor
if [ -d ".venv" ]; then
    source .venv/bin/activate
fi
functions-framework --target=extract_pdf --port=9201 &
PDF_PID=$!
cd ..

echo "Starting TTS Service on port 9202..."
cd tts-service
if [ -d ".venv" ]; then
    source .venv/bin/activate
fi
export GOOGLE_APPLICATION_CREDENTIALS="/home/jason/Projects/pdf2audiobook.xyz/pdf2audiobook-477309-17cc6669f6ac.json"
functions-framework --target=synthesize_text --port=9202 &
TTS_PID=$!
cd ..

echo "Starting Orchestrator on port 9200..."
cd orchestrator
if [ -d ".venv" ]; then
    source .venv/bin/activate
fi
export PDF_PROCESSOR_URL="http://localhost:9201"
export TTS_SERVICE_URL="http://localhost:9202"
functions-framework --target=orchestrate --port=9200 &
ORCH_PID=$!
cd ..

echo "All services started."
echo "Orchestrator available at: http://localhost:9200"
echo "Press Ctrl+C to stop."

trap "kill $PDF_PID $TTS_PID $ORCH_PID" SIGINT
wait
