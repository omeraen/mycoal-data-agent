# Чат-агент для PostgreSQL

Сервис принимает текстовые и аудиозапросы. Агент ищет таблицы в каталоге Qdrant, читает актуальные данные PostgreSQL и по явной просьбе сотрудника меняет одну существующую запись. HTTP-контракт описан в [PLAN_PET.md](PLAN_PET.md).

## Docker Compose

Скопируйте `.env.example` в `.env` и задайте ключи, `BUSINESS_DATABASE_URL` и идентификаторы моделей в формате `provider/model-id`.

```bash
cp .env.example .env
```

Укажите адрес PostgreSQL, доступный из контейнеров. Для базы на машине с Docker используйте `host.docker.internal`, если PostgreSQL слушает на доступном интерфейсе. Compose настраивает LiteLLM и Qdrant по внутренним именам сервисов. В образ входят Python 3.11 и `pg_dump` 17. Для фонового обновления PostgreSQL новее 17 нужен образ с клиентом соответствующей версии.

Если нужен PostgreSQL в этом же стеке, задайте `POSTGRES_PASSWORD`, используйте `postgres` в DSN и запустите профиль `local-db`. Загрузите бизнес-схему и роли штатными миграциями вашего приложения.

```bash
docker compose --profile local-db up -d --wait postgres
docker compose --profile local-db exec -T postgres \
  sh -c 'psql -v ON_ERROR_STOP=1 -U postgres -d "$POSTGRES_DB"' < /path/to/business.sql
```

Запустите стек. Для встроенного PostgreSQL сохраните `--profile local-db` в команде `up`.

```bash
docker compose up -d --build --wait
```

`catalog-init` публикует каталог из `ddl.sql`, если для заданной модели эмбеддингов ещё нет опубликованной коллекции. Qdrant, обновляемый DDL и встроенный PostgreSQL хранят данные в именованных томах. Compose публикует API на всех интерфейсах хоста на порту `HTTP_PORT`. LiteLLM и Qdrant доступны внутри сети Compose.

Запускайте ежедневное обновление одной задачей планировщика из корня проекта.

```bash
docker compose run --rm schema-refresh
```

## Локальный запуск Python

Установите Python 3.11 и `pg_dump` той же или более новой основной версии, чем сервер PostgreSQL. Интеграция проверена на PostgreSQL 17. Подготовьте доступ к бизнес-базе и к моделям через LiteLLM Proxy.

```bash
uv venv --python 3.11 --allow-existing .venv
uv pip sync --python .venv/bin/python requirements.txt
cp .env.example .env
```

Заполните в `.env` `API_KEY`, `BUSINESS_DATABASE_URL` и параметры LiteLLM. В `BUSINESS_SCHEMAS` укажите бизнес-схемы JSON-массивом. Роль `BUSINESS_DATABASE_URL` получает `USAGE` на эти схемы и права `SELECT`, `UPDATE` и `INSERT` на разрешённые бизнес-данные. Разворачивайте сами бизнес-схемы штатными миграциями приложения. `ddl.sql` служит источником описаний для начального каталога.

История хранится в PostgreSQL в схеме `pet_chat`. Для отдельной роли или базы задайте `HISTORY_DATABASE_URL`. Роль истории должна иметь возможность создавать таблицы в `pet_chat`. Администратор может создать схему командой `CREATE SCHEMA pet_chat AUTHORIZATION pet_history` для роли `pet_history`.

Запустите Qdrant с постоянным томом или укажите адрес существующего экземпляра Qdrant 1.16+ в `QDRANT_URL`.
Для запуска с существующими данными укажите имя текущего тома в аргументе `-v`.

```bash
docker run -d --name qdrant -p 127.0.0.1:6333:6333 \
  -v qdrant-data:/qdrant/storage qdrant/qdrant:v1.16.3
```

Для локального прокси укажите `CHAT_MODEL`, `SCHEMA_MODEL`, `EMBEDDING_MODEL` и `STT_MODEL` в формате `provider/model-id`. Задайте `PROVIDER_API_KEY` и при необходимости `PROVIDER_BASE_URL`. Чат-модель должна поддерживать вызовы инструментов и потоковую выдачу, фоновая модель — структурированный ответ, модель эмбеддингов — русский и узбекский языки, а STT — распознавание WAV. Запустите прокси в отдельном терминале из корня проекта.

```bash
.venv/bin/litellm --config litellm.yaml --host 127.0.0.1 --port 4000
```

Для действующего прокси задайте `LITELLM_BASE_URL` с путём `/v1`, `LITELLM_API_KEY` и имена опубликованных моделей. Сначала опубликуйте начальный каталог, затем запустите HTTP-сервис.

```bash
.venv/bin/python -m schema_refresh --bootstrap
.venv/bin/python -m uvicorn main:create_app --factory --host 127.0.0.1 --port 8000
```

Все маршруты требуют заголовок `X-API-Key`. Подставьте значение `API_KEY` из `.env` в переменную `API_KEY` текущего терминала для примеров.

```bash
curl -fsS -H "X-API-Key: $API_KEY" http://127.0.0.1:8000/health/ready

curl -fsS -H "X-API-Key: $API_KEY" -H 'Content-Type: application/json' \
  -d '{"session":"dialog-1","message":"Сколько сотрудников сейчас работает в Navoiyazot?"}' \
  http://127.0.0.1:8000/api/v1/chat

curl -fsSN -H "X-API-Key: $API_KEY" -F session=dialog-1 -F file=@question.wav \
  http://127.0.0.1:8000/api/v1/stt/stream

curl -fsS -H "X-API-Key: $API_KEY" \
  'http://127.0.0.1:8000/api/v1/history?session=dialog-1&limit=50'
```

## Обновление каталога

Добавьте ежедневный запуск в планировщик. Например, запись `crontab` с запуском в 03:00 по часовому поясу планировщика выглядит так.

```cron
0 3 * * * cd /absolute/path/to/project && .venv/bin/python -m schema_refresh
```

Задача читает схему и до пяти строк из каждой таблицы в `BUSINESS_SCHEMAS`. Роли задачи нужен прямой доступ к PostgreSQL и право чтения этих таблиц. Настройте бизнес-роль и провайдера модели с учётом того, какие данные можно передавать через шлюз. Оставляйте одну задачу публикации на каталог и путь к DDL. Версии коллекций сохраняются для уже начатых запросов. При замене модели эмбеддингов задайте новый идентификатор `EMBEDDING_MODEL`, опубликуйте новую версию каталога и сохраните прежний маршрут LiteLLM до завершения запросов к старой коллекции.
