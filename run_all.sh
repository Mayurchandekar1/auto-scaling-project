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
    echo "Stopping app and monitor..."
    pkill -f "python app.py" 2>/dev/null
    pkill -f "python monitor.py" 2>/dev/null
    echo "Stopped."
    exit 0
}

trap cleanup INT TERM

echo "======================================"
echo " AUTO SCALING DEMO - ONE SCRIPT RUN"
echo "======================================"

cd "$PROJECT_DIR" || exit 1

if [ ! -d "$VENV_DIR" ]; then
    echo "Virtual environment not found. Creating it..."
    python3 -m venv venv
fi

source "$VENV_DIR/bin/activate"

pip install -q flask psutil requests >/dev/null 2>&1

echo "Cleaning old processes..."
pkill -f "python app.py" 2>/dev/null
pkill -f "python monitor.py" 2>/dev/null

: > "$APP_LOG"
: > "$MONITOR_LOG"

echo "Setting GCP project..."
gcloud config set project "$GCP_PROJECT" >/dev/null 2>&1

echo "Starting Flask app..."
cd "$APP_DIR" || exit 1
nohup python app.py > "$APP_LOG" 2>&1 &
sleep 3

echo "Starting monitor..."
cd "$SCRIPTS_DIR" || exit 1
nohup python monitor.py > "$MONITOR_LOG" 2>&1 &
sleep 2

while true; do
    clear
    echo "======================================"
    echo " AUTO SCALING DEMO - CONTROL PANEL"
    echo "======================================"
    echo ""
    echo "1. Show app log"
    echo "2. Show monitor log"
    echo "3. Trigger CPU load"
    echo "4. Check GCP instances"
    echo "5. Check local app"
    echo "6. Stop everything and exit"
    echo ""
    read -p "Enter choice: " choice

    case $choice in
        1)
            echo ""
            echo "----- APP LOG -----"
            tail -n 30 "$APP_LOG"
            echo ""
            read -p "Press Enter to continue..."
            ;;
        2)
            echo ""
            echo "----- MONITOR LOG -----"
            tail -n 30 "$MONITOR_LOG"
            echo ""
            read -p "Press Enter to continue..."
            ;;
        3)
            echo ""
            echo "Triggering CPU load in background..."
            curl -s http://127.0.0.1:5000/load >/dev/null 2>&1 &
            echo "Load started."
            echo ""
            read -p "Press Enter to continue..."
            ;;
        4)
            echo ""
            echo "----- GCP INSTANCES -----"
            gcloud compute instance-groups managed list-instances "$INSTANCE_GROUP" --region="$REGION"
            echo ""
            read -p "Press Enter to continue..."
            ;;
        5)
            echo ""
            echo "----- LOCAL APP RESPONSE -----"
            curl -s http://127.0.0.1:5000
            echo ""
            echo ""
            read -p "Press Enter to continue..."
            ;;
        6)
            cleanup
            ;;
        *)
            echo "Invalid choice."
            sleep 1
            ;;
    esac
done
