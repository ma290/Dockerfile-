FROM python:3.10-slim

WORKDIR /app

RUN pip install --no-cache-dir requests

# create index page
RUN echo '<!DOCTYPE html><html><head><title>Ping Worker</title></head><body style="font-family:Arial;text-align:center;margin-top:100px"><h2>Ping Worker Running 🚀</h2><p>Multiple URLs are being pinged every hour.</p></body></html>' > index.html

# create python app
RUN echo 'import time,requests,os,threading\n\
from http.server import SimpleHTTPRequestHandler\n\
from socketserver import TCPServer\n\
\n\
URLS=os.getenv(\"PING_URLS\",\"https://example.com\").split(\",\")\n\
\n\
def ping():\n\
    while True:\n\
        for url in URLS:\n\
            try:\n\
                r=requests.get(url.strip())\n\
                print(\"Ping:\",url,\"Status:\",r.status_code)\n\
            except Exception as e:\n\
                print(\"Ping failed\",url,e)\n\
        time.sleep(3600)\n\
\n\
threading.Thread(target=ping,daemon=True).start()\n\
\n\
PORT=7860\n\
with TCPServer((\"\",PORT),SimpleHTTPRequestHandler) as httpd:\n\
    print(\"Server running on\",PORT)\n\
    httpd.serve_forever()' > app.py

EXPOSE 7860

CMD ["python","app.py"]
