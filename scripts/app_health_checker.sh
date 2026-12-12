
#!/bin/bash

# Application Health Checker

URL="https://www.google.com"

HTTP_CODE=$(curl -L -s -o /dev/null -w "%{http_code}" --max-time 10 "$URL")

if [[ "$HTTP_CODE" -ge 200 && "$HTTP_CODE" -lt 400 ]]; then
    echo "Application Status: UP"
    echo "HTTP Status Code: $HTTP_CODE"
else
    echo "Application Status: DOWN"
    echo "HTTP Status Code: $HTTP_CODE"
fi
