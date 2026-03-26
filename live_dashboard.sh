#!/bin/bash

PROJECT_DIR="$HOME/autoscale-project"
APP_DIR="$PROJECT_DIR/app"
SCRIPTS_DIR="$PROJECT_DIR/scripts"
LOG_DIR="$PROJECT_DIR/logs"
VENV_DIR="$PROJECT_DIR/venv"

APP_LOG="$LOG_DIR/app.log"
MONITOR_LOG="$LOG_DIR/monitor.log"

INSTANCE_GROUP="instance-group-1"
REGION="asia-south1"
GCP_PROJECT="dev-acolyte-488810-h5"

mkdir -p "$LOG_DIR"

cleanup() {
    echo ""
    echo "🛑 Stopping everything..."
    pkill -f "python app.py" 2>/dev/null
    pkill -f "python monitor.py" 2>/dev/null
    exit 0
}

trap cleanup INT TERM

echo "🚀 Starting system..."

cd "$PROJECT_DIR" || exit 1

# Activate venv
if [ ! -d "$VENV_DIR" ]; then
    python3 -m venv venv
fi

source "$VENV_DIR/bin/activate"
pip install -q flask psutil requests >/dev/null 2>&1

# Kill old processes
pkill -f "python app.py" 2>/dev/null
pkill -f "python monitor.py" 2>/dev/null

# Clear logs
: > "$APP_LOG"
: > "$MONITOR_LOG"

# Set GCP project
gcloud config set project "$GCP_PROJECT" >/dev/null 2>&1

# Start app
cd "$APP_DIR"
nohup python app.py > "$APP_LOG" 2>&1 &
sleep 3

# Start monitor
cd "$SCRIPTS_DIR"
nohup python monitor.py > "$MONITOR_LOG" 2>&1 &
sleep 2

# AUTO DASHBOARD LOOP
while true; do
    clear
    echo "========================================="
    echo " 🚀 AUTO-SCALING LIVE DASHBOARD"
    echo "========================================="
    echo ""

    echo "🌐 LOCAL APP:"
    curl -s http://127.0.0.1:5000 || echo "App not responding"
    echo ""
    echo ""

    echo "📊 CPU MONITOR (last logs):"
    tail -n 5 "$MONITOR_LOG"
    echo ""

    echo "☁️ GCP INSTANCES:"
    gcloud compute instance-groups managed list-instances "$INSTANCE_GROUP" \
        --region="$REGION" 2>/dev/null | tail -n +2
    echo ""

    echo "🔥 To trigger load: open"
    echo "http://<VM-IP>:5000/load"
    echo ""

    echo "⏳ Refreshing every 3 seconds... (CTRL+C to stop)"
    sleep 3
done
