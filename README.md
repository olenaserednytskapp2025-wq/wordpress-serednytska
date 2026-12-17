# WordPress + MySQL + Nginx (SSL) у Docker Compose

Розрахунково-графічна робота з дисципліни «Операційні системи».
Виконала: Середницька О.А., група ПП-23, НУ «Львівська політехніка», 2026.

Багатоконтейнерна інсталяція WordPress, розгорнута на двох машинах — Windows 11
(хост VirtualBox, Docker Desktop) і віртуальній машині Ubuntu 26.04 — з’єднаних у мережу
VirtualBox Host-only `192.168.56.0/24`.

| Контейнер | Образ | Призначення |
|---|---|---|
| `db-serednytska` | `mysql:8.0` | база даних WordPress |
| `wordpress-serednytska` | `wordpress:5.1.1-fpm-alpine` | PHP-FPM з файлами WordPress, порт 9000 |
| `webserver-serednytska` | `nginx:1.15.12-alpine` | вебсервер, порти 80 → 443 (HTTPS) |

## Структура

```
wordpress-serednytska/
├── docker-compose.yml        опис трьох сервісів, томів і мережі
├── .env.example              шаблон змінних середовища (.env не публікується)
├── .gitignore / .dockerignore
├── nginx-conf/nginx.conf     конфігурація Nginx (HTTP→HTTPS, PHP через FastCGI)
├── scripts/
│   ├── setup-ubuntu.sh       повне розгортання на Ubuntu
│   ├── setup-windows.ps1     повне розгортання на Windows
│   ├── gen-cert.sh / .ps1    створення ключа і самопідписного сертифіката
│   └── renew-cert.sh / .ps1  автоматичне оновлення сертифіката (cron / Task Scheduler)
├── vm-network/               Host-only мережа (nmcli для Ubuntu, hosts і брандмауер для Windows)
└── screenshots/              скріншоти виконання роботи
```

## Мережа віртуальних машин

| Машина | ОС | Адреса в Host-only мережі | Ім’я сайту для іншої машини |
|---|---|---|---|
| хост | Windows 11 + Docker Desktop (WSL 2) | 192.168.56.1 | `win.olena-serednytska.local` |
| VM у VirtualBox | Ubuntu 26.04 LTS (NAT + Host-only) | 192.168.56.10 | `ubuntu.olena-serednytska.local` |

Windows-частину виконано на самому хості: на ньому увімкнено Hyper-V, тому VirtualBox
не підтримує вкладену віртуалізацію, потрібну для Docker усередині ще однієї Windows VM.

## Запуск на Ubuntu

```bash
git clone https://github.com/olenaserednytskapp2025-wq/wordpress-serednytska.git
cd wordpress-serednytska
sudo bash scripts/setup-ubuntu.sh
```

## Запуск на Windows

Потрібні Docker Desktop (WSL 2) і OpenSSL (входить до Git for Windows). Записи в hosts і правила
брандмауера потребують прав адміністратора (`vm-network\windows-hostonly.ps1` і крок 2 скрипта),
решту можна виконувати від звичайного користувача:

```powershell
git clone https://github.com/olenaserednytskapp2025-wq/wordpress-serednytska.git $HOME\wordpress-serednytska
cd $HOME\wordpress-serednytska
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\setup-windows.ps1
```

Якщо порт 80 на Windows уже зайнятий (наприклад, IIS), скрипт записує в `.env` перший вільний
порт з 8080, 8081, 8088 (`HTTP_PORT`); HTTPS завжди працює на 443.

Після запуску сайт доступний за адресою https://olena-serednytska.local.

## Корисні команди

```bash
docker compose ps                    # стан сервісів
docker compose logs wordpress-serednytska
docker compose down                  # зупинити
docker compose down -v               # зупинити і видалити томи з базою
```
