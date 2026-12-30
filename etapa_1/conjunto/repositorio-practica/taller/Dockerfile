# Servidor de práctica del taller, para quien no puede correr una VM.
FROM debian:13
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      openssh-server sudo nginx curl ca-certificates man-db manpages less nano \
      iproute2 procps netbase \
 && sed -i '/listen \[::\]/d' /etc/nginx/sites-available/default \
 && rm -rf /var/lib/apt/lists/* /etc/ssh/ssh_host_*
COPY preparar.sh revisar.sh iniciar.sh /opt/taller/
RUN chmod 755 /opt/taller/*.sh
EXPOSE 22 80
CMD ["/opt/taller/iniciar.sh"]
