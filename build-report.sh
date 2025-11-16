#!/usr/bin/env bash

# Exit on error, undefined variables, and pipe failures
set -euo pipefail

# Trap errors and provide line number
trap 'echo "ERROR: Script failed at line $LINENO with exit code $?"' ERR

# Configuration via environment variables with defaults
MODEL_DIR="${MODEL_DIR:-/tmp/model}"
OUTPUT_DIR="${OUTPUT_DIR:-/tmp/html}"
REPORT_FORMATS="${REPORT_FORMATS:-pdf,html,rtf,ppt,odt,docx}"
REPORT_FILENAME="${REPORT_FILENAME:-model-report}"
REPORT_TITLE="${REPORT_TITLE:-Model Report}"

if [ ! -d "$MODEL_DIR" ]; then
  echo "ERROR: DIRECTORY $MODEL_DIR MISSING"
  echo "    Mount model directory using '-v <path>:$MODEL_DIR'"
  echo "    Or set MODEL_DIR environment variable"
  exit 2
fi

if [ ! -d "$OUTPUT_DIR" ]; then
  echo "ERROR: DIRECTORY $OUTPUT_DIR MISSING"
  echo "    Mount HTML output directory using '-v <path>:$OUTPUT_DIR'"
  echo "    Or set OUTPUT_DIR environment variable"
  exit 3
fi

# With help from https://github.com/ws-skeleton/eclipse-broadway/blob/9b58f8c23daaa251fba0e314e9bf6e681949cbea/init.sh#L12-L15
echo "STARTING DBUS DAEMON"

export DESKTOP=:1
mkdir -p /var/run/dbus
dbus-daemon --system --fork &
export DBUS_SESSION_BUS_ADDRESS=$(dbus-daemon --session --fork --print-address)
export NO_AT_BRIDGE=1

echo "STARTING ARCHI"

/usr/bin/xvfb-run --server-num 1 \
  /opt/Archi/Archi \
    -application com.archimatetool.commandline.app \
    -consoleLog -nosplash --abortOnException \
    --modelrepository.loadModel "$MODEL_DIR" \
    --html.createReport "$OUTPUT_DIR" \
    --jasper.format "$REPORT_FORMATS" \
    --jasper.filename "$REPORT_FILENAME" \
    --jasper.title "$REPORT_TITLE" \
    --jasper.createReport "$OUTPUT_DIR"

echo "EXPORT DONE"

#Tim Notes
# Archi CLI reference - https://github.com/archimatetool/archi/wiki/Archi-Command-Line-Interface
