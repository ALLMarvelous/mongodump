# mongodump

Simple container for uploading `mongodump`s to S3/R2 via a cron job. I made this for myself, but feel free to use it.

## Example `compose.yml`

```yaml
services:
  mongodump:
    image: ghcr.io/allmarvelous/mongodump:main
    container_name: mongodump
    environment:
      - CRON_SCHEDULE=0 2 * * *

      # MongoDB connection
      - MONGO_HOST=mongodb
      - MONGO_PORT=27017
      - MONGO_USER=admin # Optional, only if authentication is enabled
      - MONGO_PASSWORD=yourpassword # Optional, only if authentication is enabled
      - MONGO_AUTH_DB=admin # Optional, defaults to 'admin'

      # AWS S3 settings
      - AWS_ACCESS_KEY_ID=youraccesskeyid
      - AWS_SECRET_ACCESS_KEY=yoursecretaccesskey
      - AWS_BUCKET_NAME=yourbucketname
      - AWS_REGION=us-east-1
      - AWS_ENDPOINT= # Set if using a custom endpoint (like Cloudflare R2)

    restart: unless-stopped
    depends_on:
      - mongodb
```
