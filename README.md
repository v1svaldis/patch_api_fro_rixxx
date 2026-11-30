# API для панели RIXXX

Патч добавляет в [Panel Naive + Mieru by RIXXX](https://github.com/cwash797-cmd/Panel-Naive-Mieru-by-RIXXX) API для Telegram-бота и других сервисов. Через него можно выдавать, проверять, продлевать и отзывать доступ, а токен можно создать или отключить в настройках панели.

| Проверено | Результат |
| --- | --- |
| Версия панели | **1.11.7** |
| Базовый коммит | [`270ee06`](https://github.com/cwash797-cmd/Panel-Naive-Mieru-by-RIXXX/commit/270ee06f3b2a35ce739dbce2fdb23877d42f1ba5) |
| Тесты на Node.js 20 | **36 из 36 прошли** |

## Обновление панели

Для подготовки сборки нужны Git, Bash, Node.js 20 и npm.

### 1. Скачайте патч и исходники панели

Храните патч отдельно. Для каждого обновления готовьте свежую копию панели.

```bash
git -c core.autocrlf=false clone https://github.com/v1svaldis/patch_api_fro_rixxx.git rixxx-api-patch
git -c core.autocrlf=false clone --branch main https://github.com/cwash797-cmd/Panel-Naive-Mieru-by-RIXXX.git panel-next
```

### 2. Примените патч и запустите тесты

```bash
bash rixxx-api-patch/apply-api.sh panel-next &&
  npm --prefix panel-next/panel ci &&
  npm --prefix panel-next/panel test
```

Скрипт сперва проверяет совместимость. Если патч уже применён, он завершится без изменений. При конфликте скрипт остановится до записи файлов. Адаптируйте патч к новой версии и повторите проверку перед обновлением.

### 3. Обновите панель на сервере

После успешных тестов перенесите на сервер всю подготовленную папку `panel-next`. Выполните из её корня:

```bash
sudo bash update.sh --force -y
```

Обновление берёт код из соседней папки `panel/`, поэтому на сервер попадёт сборка с API. Для первой установки из той же папки используйте `sudo bash install.sh`.

## Подключение бота

1. В настройках панели откройте раздел **«API для Telegram-бота»**.
2. Создайте токен и сохраните его. Панель показывает токен при создании.
3. При добавлении сервера в боте укажите адрес панели и токен.

Для прямых запросов добавьте `/api/v1` к адресу панели. Например, так можно проверить её состояние:

```bash
curl --fail-with-body \
  -H "Authorization: Bearer ${RIXXX_API_TOKEN}" \
  "${RIXXX_PANEL_URL%/}/api/v1/health"
```

Задайте в `RIXXX_PANEL_URL` полный адрес панели, включая её префикс пути, если он настроен. В `RIXXX_API_TOKEN` укажите созданный токен.

## Файлы

| Файл | Назначение |
| --- | --- |
| [`panel-api.patch`](panel-api.patch) | API, настройки токена, обновление из подготовленной сборки и тесты |
| [`apply-api.sh`](apply-api.sh) | Проверка совместимости и применение патча |
