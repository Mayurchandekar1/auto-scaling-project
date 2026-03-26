import psutil
import time
import os

THRESHOLD_UP = 75
THRESHOLD_DOWN = 30

SCALED = False

def scale_up():
    print("⚡ CPU HIGH → Scaling UP to 3 instances", flush=True)
    os.system(
        "gcloud compute instance-groups managed resize instance-group-1 "
        "--size=3 --region=asia-south1"
    )

def scale_down():
    print("🔻 CPU LOW → Scaling DOWN to 1 instance", flush=True)
    os.system(
        "gcloud compute instance-groups managed resize instance-group-1 "
        "--size=1 --region=asia-south1"
    )

while True:
    cpu = psutil.cpu_percent(interval=5)
    print(f"CPU Usage: {cpu}%", flush=True)

    if cpu > THRESHOLD_UP and not SCALED:
        scale_up()
        SCALED = True

    elif cpu < THRESHOLD_DOWN and SCALED:
        scale_down()
        SCALED = False

    time.sleep(3)
