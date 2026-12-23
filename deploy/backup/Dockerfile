FROM postgres:17-alpine
RUN apk add --no-cache restic curl
COPY backup.sh loop.sh restore.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/*.sh
ENTRYPOINT []
CMD ["loop.sh"]
