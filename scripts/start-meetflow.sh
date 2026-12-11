
#!/bin/bash

set -e

export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:/Library/Frameworks/Python.framework/Versions/3.14/bin:$PATH"

ROOT="$HOME/Projects/MeetFlow"
BACKEND="$ROOT/backend"
LOGS="$ROOT/deployment-logs"
NGINX_CONFIG="$ROOT/media-server/nginx.conf"

mkdir -p "$LOGS"

echo "================================"
echo "       Starting MeetFlow"
echo "================================"

# Prevent duplicate services
for port in 8000 8001 8080 8081 9000 11000 13000; do
    if lsof -nP -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
        echo "Port $port is already in use."
        echo "Stop existing services before starting."
        exit 1
    fi
done

# Start MariaDB
echo "[1/5] Starting MariaDB..."
brew services start mariadb@11.8

# Wait for MariaDB
for i in {1..30}; do
    nc -z 127.0.0.1 3306 && break
    sleep 1
done

nc -z 127.0.0.1 3306

# Start Redis, scheduler and worker
echo "[2/5] Starting Frappe services..."

cd "$BACKEND"

nohup bench start --procfile Procfile.production \
    > "$LOGS/bench.log" 2>&1 < /dev/null &

echo $! > "$LOGS/bench.pid"

# Wait for Redis
for i in {1..30}; do
    if nc -z 127.0.0.1 11000 &&
       nc -z 127.0.0.1 13000; then
        break
    fi
    sleep 1
done

nc -z 127.0.0.1 11000
nc -z 127.0.0.1 13000

# Start Gunicorn
echo "[3/5] Starting Gunicorn..."

nohup ./env/bin/gunicorn \
    --chdir sites \
    --bind 127.0.0.1:8001 \
    --workers 2 \
    --timeout 120 \
    --access-logfile - \
    frappe.app:application \
    > "$LOGS/gunicorn.log" 2>&1 < /dev/null &

echo $! > "$LOGS/gunicorn.pid"

for i in {1..30}; do
    nc -z 127.0.0.1 8001 && break
    sleep 1
done

nc -z 127.0.0.1 8001

# Start Nginx
echo "[4/5] Starting Nginx..."

nginx -t -c "$NGINX_CONFIG"
nginx -c "$NGINX_CONFIG"

# Verify backend
curl --fail --silent --show-error \
    http://127.0.0.1:8081/api/method/ping

echo ""

# Start Cloudflare Tunnel
echo "[5/5] Starting Cloudflare Tunnel..."

nohup cloudflared tunnel \
    --url http://127.0.0.1:8081 \
    > "$LOGS/cloudflared.log" 2>&1 < /dev/null &

echo $! > "$LOGS/cloudflared.pid"

PUBLIC_URL=""

for i in {1..60}; do
    PUBLIC_URL=$(grep -oE \
        'https://[a-z0-9-]+\.trycloudflare\.com' \
        "$LOGS/cloudflared.log" | head -1)

    if [ -n "$PUBLIC_URL" ] &&
       grep -q "Registered tunnel connection" \
       "$LOGS/cloudflared.log"; then
        break
    fi

    sleep 1
done

echo ""
echo "================================"

if [ -n "$PUBLIC_URL" ] &&
   grep -q "Registered tunnel connection" \
   "$LOGS/cloudflared.log"; then

    echo "MeetFlow tunnel connected!"
    echo "Public URL: $PUBLIC_URL"
    echo ""
    echo "LiveKit Webhook URL:"
    echo "$PUBLIC_URL/api/method/meetflow.webhooks.livekit_webhook"

    echo "$PUBLIC_URL" > "$LOGS/public-url.txt"
else
    echo "Tunnel connection not confirmed."
    echo "Check deployment-logs/cloudflared.log"
    exit 1
fi

echo "================================"

