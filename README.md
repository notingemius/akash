# akashi

Личный рабочий репозиторий по Akash Network.

## Структура

- **`console/`** — клон [akash-network/console](https://github.com/akash-network/console) (на момент копирования `console-api/v3.69.1`, ветка `main`). Монорепо `apps + packages`, npm workspaces, Next.js + Hono + Postgres. Подробно — см. `console/README.md`, `console/BUILD.md`, `console/CLAUDE.md`.
- **`instaraw/`** — личные деплойные скрипты и YAML для запуска ComfyUI / AI workflows (WAN2.2, Instaraw, Darkhub, AI Syndicate и т.д.) на Akash через провайдеров `h100`, `a100`, `3090/4090`.

## Quick start (console)

Требуется Node `>=24.14.1`, npm `11.11.0`, Docker.

```bash
cd console
npm install
cp -n apps/deploy-web/.env.local.sample apps/deploy-web/.env.local
cp -n apps/api/env/.env.local.sample apps/api/env/.env.local
npm run dc:up:dev -- deploy-web
```

Откроется на `http://localhost:3000`.

## Секреты

`.env` файлы (в т.ч. `instaraw/.env` с `CONSOLE_API_KEY`) **не закоммичены** — см. `.gitignore`. Локальные значения держать локально.

## Заметка

Скрипты в `instaraw/*.sh` и `.sh` в `console/` были потеряны в правах после распаковки из RAR на Linux — при клонировании на новой машине может потребоваться `chmod +x` для shell-скриптов и `dos2unix` для CRLF line endings (артефакт упаковки на Windows).
