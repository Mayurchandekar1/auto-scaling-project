from flask import Flask
import os
import time

app = Flask(__name__)

@app.route("/")
def home():
    return f"Running on: {os.uname().nodename}"

@app.route("/load")
def load():
    duration = 180  # 3 minutes
    end_time = time.time() + duration

    while time.time() < end_time:
        pass

    return "Load test completed"

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
