#!/bin/bash

set -euo pipefail

OPENSEARCH_DIR="/opt/opensearch"
CERTS_DIR="$OPENSEARCH_DIR/certs"
DATA_DIR="$OPENSEARCH_DIR/opensearch-data"
PASSWORD="Gb8%iVmQou"
OPENSEARCH_VERSION="2.14.0"

echo "✔ Updating apt and installing Docker & Compose..."
sudo apt update
sudo apt install -y docker.io docker-compose

echo "⚙ Checking for existing containers..."
for name in opensearch opensearch-dashboards; do
  if sudo docker ps -a --format '{{.Names}}' | grep -q "^$name$"; then
    echo "🧹 Removing existing container: $name"
    sudo docker rm -f "$name"
  fi
done

echo "✔ Creating OpenSearch directories..."
sudo mkdir -p "$CERTS_DIR" "$DATA_DIR"
sudo chown -R 1000:1000 "$CERTS_DIR" "$DATA_DIR"

echo "✔ Generating self-signed certificates..."
cd "$CERTS_DIR"
sudo openssl genrsa -out root-ca.key 2048
sudo openssl req -x509 -new -nodes -key root-ca.key -sha256 -days 1024 \
  -out root-ca.pem -subj "/C=DE/L=Test/O=Test/OU=SSL/CN=RootCA"

sudo openssl genrsa -out opensearch.key 2048
sudo openssl req -new -key opensearch.key -out opensearch.csr \
  -subj "/C=DE/L=Test/O=Test/OU=SSL/CN=localhost"

sudo openssl x509 -req -in opensearch.csr -CA root-ca.pem -CAkey root-ca.key \
  -CAcreateserial -out opensearch.crt -days 365 -sha256

echo "✔ Using default strong password for admin user."

echo "✔ Creating docker-compose.yml..."
cat <<EOF | sudo tee "$OPENSEARCH_DIR/docker-compose.yml" > /dev/null
version: '3.8'

services:
  opensearch:
    image: opensearchproject/opensearch:${OPENSEARCH_VERSION}
    container_name: opensearch
    environment:
      - discovery.type=single-node
      - bootstrap.memory_lock=true
      - OPENSEARCH_JAVA_OPTS=-Xms1g -Xmx1g
      - OPENSEARCH_INITIAL_ADMIN_PASSWORD=${PASSWORD}
      - plugins.security.ssl.http.enabled=true
      - plugins.security.ssl.http.pemcert_filepath=/usr/share/opensearch/config/certs/opensearch.crt
      - plugins.security.ssl.http.pemkey_filepath=/usr/share/opensearch/config/certs/opensearch.key
      - plugins.security.ssl.http.pemtrustedcas_filepath=/usr/share/opensearch/config/certs/root-ca.pem
    ulimits:
      memlock:
        soft: -1
        hard: -1
    volumes:
      - ./opensearch-data:/usr/share/opensearch/data
      - ./certs:/usr/share/opensearch/config/certs
    ports:
      - "9200:9200"
      - "9600:9600"

  opensearch-dashboards:
    image: opensearchproject/opensearch-dashboards:${OPENSEARCH_VERSION}
    container_name: opensearch-dashboards
    ports:
      - "5601:5601"
    environment:
      - OPENSEARCH_HOSTS=https://opensearch:9200
      - OPENSEARCH_USERNAME=admin
      - OPENSEARCH_PASSWORD=${PASSWORD}
      - SERVER_SSL_ENABLED=false
      - OPENSEARCH_SSL_VERIFICATIONMODE=none
    depends_on:
      - opensearch
EOF

echo "✔ Setting directory permissions..."
sudo chown -R 1000:1000 "$OPENSEARCH_DIR"

echo "✔ Starting OpenSearch stack via docker-compose..."
cd "$OPENSEARCH_DIR"
sudo docker-compose up -d

echo ""
echo "📘 Установка завершена. Полезные команды:"
echo ""
echo "📦 Управление:"
echo "  cd /opt/opensearch"
echo "  sudo docker-compose up -d        # Запуск"
echo "  sudo docker-compose down -v      # Остановка и удаление с volume"
echo "  sudo docker-compose logs -f      # Просмотр логов всех"
echo ""
echo "🧪 Проверка:"
echo "  curl -k -u admin:'$PASSWORD' https://localhost:9200"
echo "  curl -k -u admin:'$PASSWORD' https://localhost:9200/_cluster/health?pretty"
echo "  curl http://localhost:5601"
echo ""
echo "🛠 Диагностика:"
echo "  sudo docker-compose logs -f"
echo "  sudo docker logs -f opensearch"
echo "  sudo docker logs -f opensearch-dashboards"
echo ""
echo "🔐 Доступ:"
echo "  OpenSearch     → https://localhost:9200"
echo "  Dashboards UI  → http://localhost:5601"
echo "  Логин: admin"
echo "  Пароль: $PASSWORD "
echo ""
echo "Установка завершена!"