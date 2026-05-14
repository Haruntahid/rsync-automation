#!/bin/bash
# ====================================================
# Automated Rsync Backup Setup Script
# ====================================================
# Author: Harun Tahid
# Description: Automates creation of rsync backup script,
# log directory, and cron job scheduling.
# ====================================================

# === Variables ===
RSYNC_SCRIPT="/opt/scripts/god-rsync-backup.sh"
LOG_DIR="/var/log/rsync_backup"
CRON_JOB="30 12,23 * * * $RSYNC_SCRIPT >> $LOG_DIR/output_\$(date +\\%Y\\%m\\%d).log 2>> $LOG_DIR/error_\$(date +\\%Y\\%m\\%d).log"

# === Step 0: Root check ===
if [ "$EUID" -ne 0 ]; then
  echo "❌ Please run this script as root (use sudo)."
  exit 1
fi

# === Step 1: Create script directory ===
echo "➡️  Creating /opt/scripts directory (if not exists)..."
mkdir -p /opt/scripts
if [ $? -eq 0 ]; then
  echo "✅ /opt/scripts directory ready."
else
  echo "❌ Failed to create /opt/scripts directory!"
  exit 1
fi

# === Step 2: Create rsync backup script ===
echo "➡️  Creating rsync backup script..."
cat > "$RSYNC_SCRIPT" <<'EOF'
#!/bin/bash
# Rsync MySQL backup to remote server
rsync -avhP /opt/backup/mysql cmed@10.0.40.40:/home/cmed/Documents/backup_productions/
EOF

if [ $? -eq 0 ]; then
  chmod 755 "$RSYNC_SCRIPT"
  echo "✅ Rsync backup script created at $RSYNC_SCRIPT"
else
  echo "❌ Failed to create $RSYNC_SCRIPT"
  exit 1
fi

# === Step 3: Create log directory ===
echo "➡️  Creating log directory..."
mkdir -p "$LOG_DIR"
if [ $? -eq 0 ]; then
  echo "✅ Log directory created: $LOG_DIR"
else
  echo "❌ Failed to create log directory!"
  exit 1
fi

# === Step 4: Add cron job ===
echo "➡️  Adding cron job..."
(crontab -l 2>/dev/null | grep -v "$RSYNC_SCRIPT"; echo "$CRON_JOB") | crontab -

if [ $? -eq 0 ]; then
  echo "✅ Cron job added successfully!"
else
  echo "❌ Failed to add cron job!"
  exit 1
fi

# === Step 5: Final verification ===
echo "----------------------------------------"
echo "🎉 Setup complete!"
echo "Rsync Script : $RSYNC_SCRIPT"
echo "Log Directory: $LOG_DIR"
echo "Cron Job     : $CRON_JOB"
echo "----------------------------------------"
echo "You can check logs later at: $LOG_DIR"
exit 0

