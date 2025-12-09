#!/bin/sh

set -e

FORCE_MODSEC_USAGE_NORMALIZED=$(echo "$FORCE_MODSEC_USAGE" | tr '[:upper:]' '[:lower:]')
CRON_NORMALIZED=$(echo "$CRON_ENABLED" | tr '[:upper:]' '[:lower:]')

CRONTAB_PATH=/etc/crontabs/$(whoami)

if [ "$CRON_NORMALIZED" = "true" ] && [ -d "$CRS_PATH/.git" ]; then

    CRONTAB_CONTENT="$CRON_RECURRENCY sh -c 'echo \"\$(date \"+%Y-%m-%d %H:%M:%S\") - Executing git pull @ OWASP CRS Repository($CRS_PATH): \$(git -C $CRS_PATH pull 2>&1 | tr \"\n\" \" \")\" >> /var/log/cron.log 2>&1'"

    if ! grep -qF "$CRONTAB_CONTENT" "$CRONTAB_PATH"; then
        echo "$CRONTAB_CONTENT" > "$CRONTAB_PATH" 
    fi

    echo "[init] Cron enabled, starting crond..."
    crond -L /var/log/cron.log -l $CRON_VERBOSITY_LEVEL &
else
    echo "[init] Cron disabled, skipping."
fi