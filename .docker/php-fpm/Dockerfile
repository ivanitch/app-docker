# ================= Base =================
FROM php:8.4-fpm-alpine AS base

# Устанавливаем runtime- и build-time системные зависимости
RUN apk add --no-cache \
    bash \
    git \
    # Runtime-зависимости для PHP-расширений (будут явно сохранены)
    libpng \
    libjpeg-turbo \
    freetype \
    icu \
    libzip \
    # Build-time зависимости (будут удалены в prod стадии)
    libpng-dev \
    libjpeg-turbo-dev \
    freetype-dev \
    icu-dev \
    libzip-dev \
    curl-dev \
    autoconf \
    g++ \
    make \
    unzip \
    mariadb-client \
    tzdata \
    oniguruma-dev \
    php84-dev \
    linux-headers \
    && rm -rf /var/cache/apk/*

# PHP расширения
# Они скомпилируются, используя dev-пакеты, и будут работать с runtime-библиотеками.
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    pdo_mysql \
    opcache \
    bcmath \
    mbstring \
    pcntl \
    intl \
    zip \
    gd

# Настройка opcache (базовая)
RUN { \
    echo "opcache.enable=1"; \
    echo "opcache.memory_consumption=256"; \
    echo "opcache.interned_strings_buffer=16"; \
    echo "opcache.max_accelerated-files=10000"; \
    } > /usr/local/etc/php/conf.d/opcache-recommended.ini

# Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Пользователь и группа 'www-data' уже существуют в базовом образе php-fpm-alpine.
# Нет необходимости создавать их заново.
# Просто убедимся, что рабочая директория принадлежит этому пользователю.

WORKDIR /app
RUN chown -R www-data:www-data /app

# ================= Development =================
FROM base AS dev

USER root

# Дополнительные инструменты для разработки
# Разделяем команды для лучшей отладки и кэширования слоев
RUN apk add --no-cache nodejs npm
RUN npm install -g yarn
RUN pecl install xdebug
RUN docker-php-ext-enable xdebug

# Настройки Xdebug
RUN { \
    echo "xdebug.mode=develop,debug"; \
    echo "xdebug.client_host=host.docker.internal"; \
    echo "xdebug.start_with_request=yes"; \
    echo "xdebug.discover_client_host=0"; \
    } > /usr/local/etc/php/conf.d/xdebug.ini

# В dev пересобираем кеш при изменении файлов
RUN echo "opcache.validate_timestamps=1" > /usr/local/etc/php/conf.d/opcache-dev.ini

USER www-data

CMD ["php-fpm"]


# ================= Production =================
FROM base AS prod

USER root

# Дополнительная оптимизация для production
RUN echo "opcache.validate_timestamps=0" > /usr/local/etc/php/conf.d/opcache-prod.ini \
    && echo "expose_php=off" >> /usr/local/etc/php/conf.d/security.ini

# Очистка ненужных build-time пакетов для уменьшения образа
RUN apk del --purge \
    autoconf g++ make \
    libpng-dev libjpeg-turbo-dev freetype-dev icu-dev libzip-dev \
    curl-dev oniguruma-dev php84-dev linux-headers \
    && rm -rf /var/cache/apk/*
# Примечание: runtime-библиотеки (libpng, libjpeg-turbo, freetype, icu, libzip)
# остаются, так как они были явно установлены и нужны для работы расширений.

USER www-data

CMD ["php-fpm"]
