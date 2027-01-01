#!/bin/bash

mkdir -p "$1"
chgrp "$2" "$1"
chmod 2770 "$1"

cat > /etc/logrotate.d/app <<'EOF'
/var/log/app/*.log {
    daily
    rotate 7
    missingok
    notifempty
    create 0640 root www-data
}
EOF

chown root:root /etc/logrotate.d/app
chmod 644 /etc/logrotate.d/app
