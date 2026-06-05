FROM mariadb:12

COPY 60-galera.cnf /etc/mysql/mariadb.conf.d/60-galera.cnf

RUN apt update && apt install -y \
    openssh-server \
    iproute2 \
    iputils-ping \
    vim \ 
    nano

CMD ["/usr/local/bin/docker-entrypoint.sh", "mariadbd"]