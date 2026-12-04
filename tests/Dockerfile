FROM composer:2
WORKDIR /tests
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --no-plugins --no-scripts --prefer-dist
COPY behat.yml ./
COPY features/ features/
ENTRYPOINT ["vendor/bin/behat", "--strict", "--no-colors"]
