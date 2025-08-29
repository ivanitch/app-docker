.PHONY: all help build up down restart reload ps logs app db

# Подключаем .env файл
include .env
# Правильно экспортируем переменные из .env, удаляя возможные символы возврата каретки (\r)
export $(shell grep -v '^#' .env | sed 's/\r$$//g')

# Явно извлекаем APP_NAME из .env и обрезаем лишние символы
APP_NAME := $(shell grep '^APP_NAME=' .env | cut -d '=' -f 2 | tr -d '\r\n')

# Условные переменные для DEV/PROD
ifeq ($(APP_ENV),dev)
    DB_ROOT_PASSWORD=$(DB_ROOT_PASSWORD_LOCAL)
    DB_NAME=$(DB_NAME_LOCAL)
    DB_USER=$(DB_USER_LOCAL)
    DB_PASSWORD=$(DB_PASSWORD_LOCAL)
    APP_DOMAIN=$(APP_DOMAIN_LOCAL)
    ADMIN_DOMAIN=$(ADMIN_DOMAIN_LOCAL)
    LETSENCRYPT_EMAIL=$(LETSENCRYPT_EMAIL_LOCAL)
    PHP_TARGET=dev
    NGINX_CONF_FILE=local.conf
else
    DB_ROOT_PASSWORD=$(DB_ROOT_PASSWORD_PROD)
    DB_NAME=$(DB_NAME_PROD)
    DB_USER=$(DB_USER_PROD)
    DB_PASSWORD=$(DB_PASSWORD_PROD)
    APP_DOMAIN=$(APP_DOMAIN_PROD)
    ADMIN_DOMAIN=$(ADMIN_DOMAIN_PROD)
    LETSENCRYPT_EMAIL=$(LETSENCRYPT_EMAIL_PROD)
    PHP_TARGET=prod
    NGINX_CONF_FILE=prod.conf
endif

# Главный таргет, который вызывается по умолчанию
all: help

# Помощь по командам
help:
	@echo "Usage: make [command]"
	@echo ""
	@echo "Commands:"
	@echo "  build    Build and start containers for the current APP_ENV"
	@echo "  up       Start containers"
	@echo "  stop     Stop containers"
	@echo "  down     Stop and remove containers (with volumes)"
	@echo "  restart  Restart containers"
	@echo "  ps       Show container status"
	@echo "  logs     Tail logs"
	@echo "  app      Enter php-fpm container"
	@echo "  db       Enter mariadb container"

# Переменные для Docker Compose
COMPOSE_VARS = APP_NAME=$(APP_NAME) \
               DB_ROOT_PASSWORD=$(DB_ROOT_PASSWORD) \
               DB_NAME=$(DB_NAME) \
               DB_USER=$(DB_USER) \
               DB_PASSWORD=$(DB_PASSWORD) \
               APP_DOMAIN=$(APP_DOMAIN) \
               ADMIN_DOMAIN=$(ADMIN_DOMAIN) \
               LETSENCRYPT_EMAIL=$(LETSENCRYPT_EMAIL) \
               PHP_TARGET=$(PHP_TARGET) \
               APP_ENV=$(APP_ENV) \
               NGINX_CONF_FILE=$(NGINX_CONF_FILE) \
               XDEBUG_MODE=$(XDEBUG_MODE) \
               XDEBUG_CLIENT_HOST=$(XDEBUG_CLIENT_HOST) \
               XDEBUG_START_WITH_REQUEST=$(XDEBUG_START_WITH_REQUEST) \
               NGINX_VERSION=$(NGINX_VERSION) \
               PHP_VERSION=$(PHP_VERSION) \
               MARIADB_VERSION=$(MARIADB_VERSION)


# Build и запуск
build:
	@echo "🚀 Starting building project in $(APP_ENV) mode..."
	@$(COMPOSE_VARS) docker compose up -d --build

# Запуск
up:
	@echo "🚀 Starting up project in $(APP_ENV) mode..."
	@$(COMPOSE_VARS) docker compose up -d

# Остановка
stop:
	@docker compose stop

# Остановка и удаление
down:
	@docker compose down -v

# Перезапуск
restart:
	@docker compose restart

# Статус
ps:
	@docker compose ps

# Логи
logs:
	@docker compose logs -f

# Вход в контейнер php-fpm
app:
	@docker compose exec php-fpm sh

# Вход в контейнер mariadb
db:
	@docker compose exec mariadb sh
