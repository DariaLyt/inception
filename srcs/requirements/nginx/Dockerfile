FROM alpine:3.22

RUN apk update && apk add --no-cache nginx openssl curl

COPY conf/nginx.conf /etc/nginx/http.d/default.conf

RUN mkdir -p /run/nginx

RUN mkdir -p /etc/nginx/ssl && openssl req -x509 -nodes -days 365 \
	-newkey rsa:2048 -keyout /etc/nginx/ssl/inception.key \
	-out /etc/nginx/ssl/inception.crt \
	-subj "/C=FI/ST=Uusimaa/L=Helsinki/O=42/OU=Inception/CN=dlytvync.42.fr"

CMD ["nginx", "-g", "daemon off;"]
