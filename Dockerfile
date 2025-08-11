FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Install necessary packages
RUN apt-get update && \
    apt-get install -y curl gnupg awscli cron gzip tar && \
    apt-get clean

# Install MongoDB tools
RUN curl -fsSL https://fastdl.mongodb.org/tools/db/mongodb-database-tools-ubuntu2204-x86_64-100.12.2.deb -o mongodb-tools.deb && \
    dpkg -i mongodb-tools.deb || apt-get install -f -y && \
    rm mongodb-tools.deb

# Copy the backup script into the container
COPY backup.sh /usr/local/bin/backup.sh
RUN chmod +x /usr/local/bin/backup.sh

# Create directory for backups
RUN mkdir -p /backups

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
CMD ["/entrypoint.sh"]