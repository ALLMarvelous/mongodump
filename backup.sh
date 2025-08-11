#!/bin/bash

set -e

# Configurable variables
DATE=$(date +%F_%H-%M)
BACKUP_DIR="/backups"
DUMP_DIR="$BACKUP_DIR/mongodump-$DATE"
ARCHIVE_NAME="mongodump-$DATE.tar.gz"

# Environment variables
: "${MONGO_HOST:=mongo}"
: "${MONGO_PORT:=27017}"
: "${AWS_BUCKET_NAME:?You must set AWS_BUCKET_NAME}"
: "${AWS_REGION:=us-east-1}"
: "${AWS_ENDPOINT:=}"  # For R2 compatibility, can be empty
: "${MONGO_USER:=}"
: "${MONGO_PASSWORD:=}"
: "${MONGO_AUTH_DB:=admin}"

echo "=============================================="
echo "[*] Starting backup at $DATE"
echo "[*] Configuration:"
echo "    MONGO_HOST: $MONGO_HOST"
echo "    MONGO_PORT: $MONGO_PORT"
echo "    MONGO_AUTH_DB: $MONGO_AUTH_DB"
echo "    MONGO_USER: ${MONGO_USER:+***SET***}"
echo "    MONGO_PASSWORD: ${MONGO_PASSWORD:+***SET***}"
echo "    AWS_BUCKET_NAME: $AWS_BUCKET_NAME"
echo "    AWS_REGION: $AWS_REGION"
echo "    AWS_ENDPOINT: ${AWS_ENDPOINT:-'(default)'}"
echo "    BACKUP_DIR: $BACKUP_DIR"
echo "    ARCHIVE_NAME: $ARCHIVE_NAME"
echo "=============================================="

# Create dump
echo "[*] Creating MongoDB dump..."
if [ -n "$MONGO_USER" ] && [ -n "$MONGO_PASSWORD" ]; then
  echo "[*] Using authenticated connection"
  mongodump --uri="mongodb://$MONGO_USER:$MONGO_PASSWORD@$MONGO_HOST:$MONGO_PORT/?authSource=$MONGO_AUTH_DB" --out="$DUMP_DIR"
else
  echo "[*] Using unauthenticated connection"
  mongodump --uri="mongodb://$MONGO_HOST:$MONGO_PORT" --out="$DUMP_DIR"
fi
echo "[*] MongoDB dump completed successfully"

# Compress
echo "[*] Compressing backup..."
tar -czf "$BACKUP_DIR/$ARCHIVE_NAME" -C "$BACKUP_DIR" "mongodump-$DATE"
rm -rf "$DUMP_DIR"

echo "[*] Backup compressed to $ARCHIVE_NAME"
echo "[*] Archive size: $(du -h "$BACKUP_DIR/$ARCHIVE_NAME" | cut -f1)"

# Upload to S3 or R2
echo "[*] Uploading backup to S3/R2..."
if [ -n "$AWS_ENDPOINT" ]; then
  echo "[*] Using custom endpoint: $AWS_ENDPOINT"
  aws --endpoint-url "$AWS_ENDPOINT" s3 cp "$BACKUP_DIR/$ARCHIVE_NAME" s3://$AWS_BUCKET_NAME/mongodb/$ARCHIVE_NAME
else
  echo "[*] Using default AWS S3 endpoint in region: $AWS_REGION"
  aws s3 cp "$BACKUP_DIR/$ARCHIVE_NAME" s3://$AWS_BUCKET_NAME/mongodb/$ARCHIVE_NAME --region $AWS_REGION
fi

echo "[*] Backup uploaded successfully to s3://$AWS_BUCKET_NAME/mongodb/$ARCHIVE_NAME"

# Clean up local backup file
rm -f "$BACKUP_DIR/$ARCHIVE_NAME"
echo "[*] Local backup file cleaned up"

echo "[*] Backup process completed successfully at $(date)"
echo "=============================================="