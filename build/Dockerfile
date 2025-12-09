ARG NGINX_VERSION=1.29.3
ARG BUILDER_VERSION=3.22

FROM alpine:${BUILDER_VERSION} AS builder
ARG NGINX_VERSION=${NGINX_VERSION}

ARG WORKDIR_PATH=/usr/local/src

WORKDIR ${WORKDIR_PATH}

# Dependencies
RUN apk update && apk upgrade && apk add curl git build-base git pcre pcre-dev zlib zlib-dev openssl-dev \
  libxml2 libxml2-dev yajl-dev geoip-dev libtool automake autoconf \
  pkgconf cmake curl pcre2-dev linux-headers

# Modsec
RUN git clone --depth 1 https://github.com/owasp-modsecurity/ModSecurity && \
    cd ModSecurity && \
    git submodule init && \
    git submodule update && \
    chmod +x build.sh && \
    ./build.sh && \
    ./configure && \
    make -j$(nproc) && \
    make install

# Modsec connector
RUN cd ${WORKDIR_PATH}
RUN git clone --depth 1 https://github.com/owasp-modsecurity/ModSecurity-nginx

RUN cd ${WORKDIR_PATH}
RUN curl -O https://nginx.org/download/nginx-${NGINX_VERSION}.tar.gz && \ 
    tar -xzf nginx-${NGINX_VERSION}.tar.gz && \
    cd nginx-${NGINX_VERSION} && \
    ./configure --with-compat --add-dynamic-module=../ModSecurity-nginx && \
    make modules

# Final build
FROM nginx:${NGINX_VERSION}-alpine-slim

ENV FORCE_MODSEC_USAGE=true
ENV CRON_ENABLED=true
ENV MODSEC_URI=https://raw.githubusercontent.com/owasp-modsecurity/ModSecurity/v3/master
ENV MODSEC_PATH=/etc/modsecurity
ENV MODSEC_RULES_FILENAME=modsecurity.conf
ENV CRS_GIT_URI=https://github.com/coreruleset/coreruleset.git
ENV CRS_PATH=/etc/crs
ENV CRS_SETUP_FILENAME=crs-setup.conf
ENV CRON_VERBOSITY_LEVEL=9
ENV CRON_RECURRENCY="0 3 * * *"
ENV CUSTOM_RULES_PATH=/etc/custom_rules

RUN apk add --no-cache geoip libxml2 yajl libstdc++ git busybox-suid

RUN mkdir -p /opt/nginx && mkdir -p /var/log/nginx && cp -af /etc/nginx /opt

COPY --from=builder /usr/local/modsecurity/lib /usr/local/modsecurity/lib
COPY --from=builder /usr/local/src/nginx-${NGINX_VERSION}/objs/ngx_http_modsecurity_module.so /opt/compiled_modules/
COPY ./docker-entrypoint.d/* /docker-entrypoint.d
RUN chmod +x /docker-entrypoint.d/*