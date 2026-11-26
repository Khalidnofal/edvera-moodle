FROM php:8.3-apache-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git unzip libicu-dev libzip-dev libpng-dev \
    libjpeg62-turbo-dev libfreetype6-dev libxml2-dev libonig-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j2 mysqli intl zip gd soap exif mbstring opcache \
    && a2enmod rewrite headers remoteip \
    && rm -rf /var/lib/apt/lists/*

ARG MOODLE_VERSION=5019
RUN curl -fSL "https://download.moodle.org/download.php/direct/stable501/moodle-5.1.9.tgz" -o /tmp/moodle.tgz \
    && mkdir -p /var/www/html \
    && tar -xzf /tmp/moodle.tgz -C /tmp \
    && cp -a /tmp/moodle/. /var/www/html/ \
    && rm -rf /tmp/moodle /tmp/moodle.tgz \
    && chown -R www-data:www-data /var/www/html \
    && mkdir -p /var/moodledata \
    && chown -R www-data:www-data /var/moodledata

ARG MOOVE_COMMIT=c2b1d0252d543f027309276d42742863dba63ed7
RUN curl -fSL "https://github.com/willianmano/moodle-theme_moove/archive/${MOOVE_COMMIT}.tar.gz" -o /tmp/moove.tgz \
&& mkdir -p /var/www/html/public/theme/moove \
&& tar -xzf /tmp/moove.tgz -C /var/www/html/public/theme/moove --strip-components=1 \
&& rm /tmp/moove.tgz \
&& chown -R www-data:www-data /var/www/html/public/theme/moove

ENV APACHE_DOCUMENT_ROOT=/var/www/html/public
RUN sed -ri 's!/var/www/html!/var/www/html/public!g' /etc/apache2/sites-available/*.conf /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf
COPY php.ini /usr/local/etc/php/conf.d/99-moodle.ini
COPY entrypoint.sh /usr/local/bin/moodle-entrypoint
RUN chmod +x /usr/local/bin/moodle-entrypoint
ENTRYPOINT ["moodle-entrypoint"]
CMD ["apache2-foreground"]
