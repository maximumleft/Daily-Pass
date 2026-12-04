FROM composer:2 AS dependencies
WORKDIR /app
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-scripts --no-plugins --no-interaction --prefer-dist

FROM debian:trixie-slim AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends php-cli php-sqlite3 php-curl ca-certificates \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=dependencies /app/vendor vendor
COPY shared shared
COPY service service
COPY platform-mock platform-mock
COPY public public
COPY bin bin
CMD ["sh", "bin/serve"]

FROM runtime AS coverage
RUN apt-get update && apt-get install -y --no-install-recommends php-pcov libfaketime \
    && ln -s "$(find /usr/lib -name libfaketime.so.1 -print -quit)" /usr/local/lib/clock.so \
    && rm -rf /var/lib/apt/lists/*
COPY tests/coverage /instrument
RUN printf '%s\n' 'pcov.enabled=1' 'pcov.directory=/app' 'pcov.exclude="~/(vendor|tests)/~"' \
    'auto_prepend_file=/instrument/collect.php' > /etc/php/8.4/cli/conf.d/99-coverage.ini
