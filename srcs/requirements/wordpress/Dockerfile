FROM alpine:3.22

RUN apk update && apk add --no-cache \
        php84 \
        php84-fpm \
        php84-mysqli \
        php84-phar \
        php84-json \
        php84-session \
        php84-mbstring \
        php84-curl \
        php84-dom \
        php84-exif \
        php84-fileinfo \
        php84-openssl \
        mariadb-client \
        wget \
        curl

RUN ln -s /usr/bin/php84 /usr/bin/php

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

RUN echo "memory_limit = -1" > /etc/php84/conf.d/memory-linit.ini

COPY conf/www.conf /etc/php84/php-fpm.d/www.conf
COPY tools/wordpress.sh /usr/local/bin/wordpress.sh

RUN chmod +x /usr/local/bin/wordpress.sh

WORKDIR /var/www/html

ENTRYPOINT ["wordpress.sh"]
