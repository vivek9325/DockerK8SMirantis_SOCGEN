# COPY copies the archive as it is; ADD unpacks a local tar archive
FROM busybox:1.36
COPY files/notes.txt /data/
COPY files/site.tar.gz /data/copied/
ADD  files/site.tar.gz /data/added/
CMD ["sh", "-c", "ls -l /data /data/copied /data/added"]
