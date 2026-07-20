FROM debian:trixie-slim
 
# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    PHP_VERSION=8.4 \
    NODE_MAJOR=20

RUN apt-get update && apt-get install -y ca-certificates && rm -rf /var/lib/apt/lists/*

COPY --chmod=644 ca.crt  /usr/local/share/ca-certificates/ffhs-ca.crt
RUN update-ca-certificates

# Install system dependencies and PHP 8.4
RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    zip \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    libcurl4-openssl-dev \
    libfreetype6-dev \
    libjpeg62-turbo-dev \
    libwebp-dev \
    libpq-dev \
    ca-certificates \
    gnupg \
    supervisor \
    && rm -rf /var/lib/apt/lists/*

# Add PHP repository and install PHP 8.4
RUN curl -sSL https://packages.sury.org/php/README.txt | bash -x \
    && apt-get update && apt-get install -y \
    php8.4-cli \
    php8.4-fpm \
    php8.4-common \
    php8.4-mysql \
    php8.4-pgsql \
    php8.4-sqlite3 \
    php8.4-zip \
    php8.4-gd \
    php8.4-mbstring \
    php8.4-curl \
    php8.4-xml \
    php8.4-bcmath \
    php8.4-intl \
    php8.4-redis \
    php8.4-imagick \
    php8.4-opcache \
    php8.4-fileinfo \
    php8.4-tokenizer \
    php8.4-dom \
    php8.4-xdebug \
    && rm -rf /var/lib/apt/lists/*

# Configure Xdebug
RUN echo "xdebug.mode=coverage,debug,develop" >> /etc/php/8.4/cli/conf.d/20-xdebug.ini \
    && echo "xdebug.start_with_request=yes" >> /etc/php/8.4/cli/conf.d/20-xdebug.ini \
    && echo "xdebug.client_host=host.docker.internal" >> /etc/php/8.4/cli/conf.d/20-xdebug.ini \
    && echo "xdebug.client_port=9003" >> /etc/php/8.4/cli/conf.d/20-xdebug.ini

# Install Composer
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Install Node.js and npm
RUN mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_$NODE_MAJOR.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y nodejs \
    && rm -rf /var/lib/apt/lists/*

# Install Playwright system dependencies and browsers
RUN apt-get update && apt-get install -y \
    xvfb \
    libnss3 \
    libatk-bridge2.0-0 \
    libdrm2 \
    libxkbcommon0 \
    libxcomposite1 \
    libxdamage1 \
    libxrandr2 \
    libgbm1 \
    libxss1 \
    libasound2 \
    && rm -rf /var/lib/apt/lists/*

# Install Playwright browsers
RUN npx playwright install-deps &&  npx playwright install

# Configure PHP
RUN sed -i "s/memory_limit = .*/memory_limit = 512M/" /etc/php/8.4/cli/php.ini \
    && sed -i "s/upload_max_filesize = .*/upload_max_filesize = 100M/" /etc/php/8.4/cli/php.ini \
    && sed -i "s/post_max_size = .*/post_max_size = 100M/" /etc/php/8.4/cli/php.ini

# Set working directory
WORKDIR /var/www/html


# Set proper permissions
RUN chown -R www-data:www-data /var/www/html

# Verify installations
RUN php -v && composer --version && node -v && npm -v
