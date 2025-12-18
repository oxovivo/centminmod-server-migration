#!/bin/bash
# migrate-domain.sh
# Script interaktif untuk backup, transfer, dan restore folder domain dari vz0 ke host tujuan

# Input nama domain
read -p "Masukkan nama domain (contoh: wms.oxocx.com): " DOMAIN_NAME

# Input alias SSH host tujuan
read -p "Masukkan alias SSH host tujuan (contoh: vz1): " SSH_HOST

# Path folder domain
DOMAIN_PATH="/home/nginx/domains/${DOMAIN_NAME}"

# Nama file backup dengan timestamp
TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
BACKUP_FILE="/root/${DOMAIN_NAME}-${TIMESTAMP}.tgz"
LOG_FILE="/root/migrate-${DOMAIN_NAME}-${TIMESTAMP}.log"

echo "==> Mulai migrasi folder domain ${DOMAIN_NAME} ke ${SSH_HOST}..." | tee -a ${LOG_FILE}

# Cek apakah folder domain ada
if [ ! -d "${DOMAIN_PATH}" ]; then
  echo "Folder ${DOMAIN_PATH} tidak ditemukan. Migrasi dibatalkan." | tee -a ${LOG_FILE}
  exit 1
fi

echo "==> Buat backup .tgz dari ${DOMAIN_PATH}..." | tee -a ${LOG_FILE}
tar -czvf ${BACKUP_FILE} -C /home/nginx/domains ${DOMAIN_NAME} | tee -a ${LOG_FILE}

echo "==> Transfer backup ke server tujuan (${SSH_HOST})..." | tee -a ${LOG_FILE}
scp ${BACKUP_FILE} ${SSH_HOST}:/root/ | tee -a ${LOG_FILE}

echo "==> Ekstrak di server tujuan (${SSH_HOST})..." | tee -a ${LOG_FILE}
ssh ${SSH_HOST} "
  echo 'Ekstrak file backup...' | tee -a ${LOG_FILE}
  tar -xzvf /root/${DOMAIN_NAME}-${TIMESTAMP}.tgz -C /home/nginx/domains/ | tee -a ${LOG_FILE}

  echo 'Auto-clean: hapus file backup di server tujuan...' | tee -a ${LOG_FILE}
  rm -f /root/${DOMAIN_NAME}-${TIMESTAMP}.tgz
"

echo "==> Auto-clean: hapus file backup di server lama..." | tee -a ${LOG_FILE}
rm -f ${BACKUP_FILE}

echo "==> Migrasi folder domain ${DOMAIN_NAME} ke ${SSH_HOST} selesai!" | tee -a ${LOG_FILE}
echo "Log tersedia di: ${LOG_FILE}"
