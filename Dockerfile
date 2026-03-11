FROM python:3.10-slim

WORKDIR /app

RUN pip install --no-cache-dir requests

# create index.html
RUN cat <<'EOF' > index.html
<!DOCTYPE html>
<html>
<head>
<title>Ping Worker</title>
</head>
<body style="font-family:Arial;text-align:center;margin-top:100px">
<h2>Ping Worker Running 🚀</h2>
<p>Your URLs are being pinged every hour.</p>
</body>
</html>
EOF


# create app.py
RUN cat <<'EOF' > app.py
import time
import requests
import os
import threading
from http.server import SimpleHTTPRequestHandler
from socketserver import TCPServer

URLS = os.getenv("PING_URLS", "https://example.com").split(",")

def ping():
    while True:
        for url in URLS:
            try:
                r = requests.get(url.strip(), timeout=10)
                print("Ping:", url, "Status:", r.status_code)
            except Exception as e:
                print("Ping failed:", url, e)
        time.sleep(3600)

threading.Thread(target=ping, daemon=True).start()

PORT = 7860

with TCPServer(("", PORT), SimpleHTTPRequestHandler) as httpd:
    print("Server running on port", PORT)
    httpd.serve_forever()
EOF


EXPOSE 7860

CMD ["python", "app.py"]
