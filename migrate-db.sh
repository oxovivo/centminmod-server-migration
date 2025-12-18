#!/bin/bash
# migrate-db.sh
# Script interaktif untuk backup, transfer, dan restore database dari vz0 ke host tujuan

# Minta input nama database
read -p "Masukkan nama database yang akan dimigrasi: " DB_NAME

# Minta input alias SSH host tujuan (misalnya vz1)
read -p "Masukkan alias SSH host tujuan (contoh: vz1): " SSH_HOST

# Nama file dump dengan timestamp biar rapi
TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
DUMP_FILE="/root/${DB_NAME}-${TIMESTAMP}.sql.gz"

echo "==> Dump database ${DB_NAME} dari server lama (vz0)..."
mysqldump ${DB_NAME} | gzip > ${DUMP_FILE}

echo "==> Transfer dump ke server tujuan (${SSH_HOST})..."
scp ${DUMP_FILE} ${SSH_HOST}:/root/

echo "==> Restore di server tujuan (${SSH_HOST})..."
ssh ${SSH_HOST} "
  DB_EXISTS=\$(mysql -u root -N -B -e \"SHOW DATABASES LIKE '${DB_NAME}';\")
  if [ \"\$DB_EXISTS\" == \"${DB_NAME}\" ]; then
    echo 'Database ${DB_NAME} sudah ada, drop dulu...'
    mysql -u root -e \"DROP DATABASE ${DB_NAME};\"
  fi

  echo 'Buat database baru...'
  mysql -u root -e \"CREATE DATABASE ${DB_NAME};\"

  echo 'Ekstrak file dump...'
  gunzip -f /root/${DB_NAME}-${TIMESTAMP}.sql.gz

  echo 'Restore isi dump ke database...'
  mysql -u root ${DB_NAME} < /root/${DB_NAME}-${TIMESTAMP}.sql
"

echo "==> Migrasi database ${DB_NAME} ke ${SSH_HOST} selesai!"
