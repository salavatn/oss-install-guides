# Admin Install Guide: OpenSearch + Dashboards (HTTPS + Docker)

## Что устанавливается

- OpenSearch (HTTPS, порт 9200)  
- OpenSearch Dashboards (HTTP, порт 5601)  
- Самоподписанные сертификаты TLS  
- Docker и Docker Compose  
- Предустановленный логин/пароль: `admin` / `Gb8%iVmQou`

---

## Минимальные требования

| Параметр     | Значение             |
|--------------|----------------------|
| Операционная система | Ubuntu 22.04 LTS     |
| RAM          | 4 ГБ (минимум)        |
| Права доступа | root или sudo         |
| Интернет     | Обязателен (для Docker) |

---

## Установка

1. Скачайте и запустите установочный скрипт:

```bash
chmod +x install-opensearch-docker.sh
sudo ./install-opensearch-docker.sh
```

Скрипт автоматически:

- Установит Docker и Docker Compose
- Сгенерирует самоподписанные сертификаты
- Создаст `docker-compose.yml`
- Запустит OpenSearch и Dashboards в контейнерах

---

## Доступ к сервисам

| Компонент             | URL                      | Доступ             |
|------------------------|---------------------------|---------------------|
| OpenSearch API         | `https://localhost:9200`  | admin / Gb8%iVmQou  |
| OpenSearch Dashboards  | `http://localhost:5601`   | admin / Gb8%iVmQou  |

> **Важно**: рекомендуется сменить пароль после установки.

---

## Проверка работоспособности

```bash
# Проверка доступа к OpenSearch
curl -k -u admin:'Gb8%iVmQou' https://localhost:9200

# Проверка состояния кластера
curl -k -u admin:'Gb8%iVmQou' https://localhost:9200/_cluster/health?pretty

# Проверка доступности Dashboards
curl http://localhost:5601
```

---

## Диагностика

```bash
# Общие логи всех контейнеров
sudo docker-compose logs -f

# Логи отдельных сервисов
sudo docker logs -f opensearch
sudo docker logs -f opensearch-dashboards

# Проверка открытых портов
ss -tuln | grep -E "9200|5601"
```

---

## Управление OpenSearch

```bash
cd /opt/opensearch

# Запуск / перезапуск
sudo docker-compose up -d

# Остановка и удаление контейнеров и volumes
sudo docker-compose down -v
```

---

## Смена пароля администратора

```bash
curl -k -XPUT "https://localhost:9200/_plugins/_security/api/internalusers/admin" \
  -u admin:'Gb8%iVmQou' \
  -H 'Content-Type: application/json' \
  -d '{"password": "NewStrongPassword123!"}'
```

---

## Удаление OpenSearch

```bash
cd /opt/opensearch
sudo docker-compose down -v
sudo rm -rf /opt/opensearch
```

---

## Пример успешного запуска

```text
✔ Updating apt and installing Docker & Compose...
✔ Creating OpenSearch directories...
✔ Generating self-signed certificates...
✔ Creating docker-compose.yml...
✔ Starting OpenSearch stack via docker-compose...
Creating network "opensearch_default" ...
Creating opensearch ...
Creating opensearch-dashboards ...
Установка завершена.
```

---

## Примечания

- Статус `yellow` в health — нормален для однонодового кластера.
- OpenSearch Dashboards может загружаться до 60 секунд после запуска.
- Устанавливаются самоподписанные сертификаты. Для прод-окружения используйте Let's Encrypt или корпоративный CA.

---

## Поддержка

Обратитесь в DevOps-команду или системного администратора при возникновении проблем с установкой, запуском или подключением.
