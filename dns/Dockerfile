FROM ubuntu:22.04
RUN apt update && apt install -y bind9
COPY named.conf /etc/bind/named.conf
COPY db.intranet.local /etc/bind/db.intranet.local
CMD ["named", "-g"]
