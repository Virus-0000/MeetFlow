
#!/bin/bash

export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:/Library/Frameworks/Python.framework/Versions/3.14/bin:$PATH"

ROOT="$HOME/Projects/MeetFlow"
LOGS="$ROOT/deployment-logs"
NGINX_CONFIG="$ROOT/media-server/nginx.conf"

echo "================================"
echo "       Stopping MeetFlow"
echo "================================"

stop_process() {
    local name="$1"
    local pid_file="$2"
    local expected="$3"

    if [ ! -f "$pid_file" ]; then
        echo "$name: No PID file found."
        return
    fi

    local pid
    pid=$(cat "$pid_file")

    if [[ "$pid" =~ ^[0-9]+$ ]] &&
       kill -0 "$pid" 2>/dev/null; then

        local command
        command=$(ps -p "$pid" -o command=)

        if [[ "$command" == *"$expected"* ]]; then
            kill -TERM "$pid"
            echo "$name: Shutdown requested."
        else
            echo "$name: PID mismatch. Skipping."
            return
        fi
    else
        echo "$name: Already stopped."
    fi

    rm -f "$pid_file"
}

# Stop public access first
stop_process "Cloudflare Tunnel" \
    "$LOGS/cloudflared.pid" "cloudflared"

# Stop Nginx gracefully
if [ -f /tmp/meetflow-nginx.pid ]; then
    nginx -s quit -c "$NGINX_CONFIG"
    echo "Nginx: Shutdown requested."
fi

# Stop Gunicorn
stop_process "Gunicorn" \
    "$LOGS/gunicorn.pid" "gunicorn"

# Stop Redis, scheduler and workers
stop_process "Frappe services" \
    "$LOGS/bench.pid" "honcho start -f Procfile.production"

rm -f "$LOGS/public-url.txt"

echo ""
echo "MariaDB remains running."
echo "Shutdown requests completed."
echo "================================"

