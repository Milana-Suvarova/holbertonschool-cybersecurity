#!/bin/bash

if [ "$EUID" -ne 0 ]; then
    echo "This script must be run as root."
    exit 1
fi

if [ "$#" -ne 1 ] || ! id "$1" >/dev/null 2>&1; then
    echo "Usage: $0 <username>"
    exit 1
fi

cat > /usr/local/bin/audit-read-secret <<'EOF'
#!/bin/bash
exec /usr/bin/cat -- /var/www/html/secret_config.php
EOF

chown root:root /usr/local/bin/audit-read-secret
chmod 755 /usr/local/bin/audit-read-secret

SUDOERS_FILE="/etc/sudoers.d/audit_gateway"

printf '%s ALL=(root) NOPASSWD: /usr/local/bin/audit-read-secret ""\n' "$1" > "$SUDOERS_FILE"

chown root:root "$SUDOERS_FILE"
chmod 440 "$SUDOERS_FILE"

visudo -cf "$SUDOERS_FILE" || exit 1

echo "Audit gateway configured for $1"
