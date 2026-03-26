#!/bin/bash
# Export Reveal.js presentation to PDF using decktape
# Usage: ./export2pdf.sh [output_filename]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT_FILE="${1:-slides.pdf}"
PRESENTATION_URL="${PRESENTATION_URL:-https://presentation.askalot.io}"

# Check if decktape is available
if ! command -v decktape &> /dev/null; then
    echo "decktape not found. Installing via npx..."
    npx decktape reveal "${PRESENTATION_URL}" "${SCRIPT_DIR}/${OUTPUT_FILE}" \
        --size 1920x1080 \
        --pause 1000
else
    decktape reveal "${PRESENTATION_URL}" "${SCRIPT_DIR}/${OUTPUT_FILE}" \
        --size 1920x1080 \
        --pause 1000
fi

echo "PDF exported to: ${SCRIPT_DIR}/${OUTPUT_FILE}"
