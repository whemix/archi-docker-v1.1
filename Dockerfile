FROM debian:stable-slim

ARG ARCHI_VER=5.5.0
ARG COARCHI_VER=0.9.4

# Create non-root user for security
RUN useradd -m -u 1000 archi

RUN apt update && \
    apt install -y wget unzip dbus xvfb libswt-gtk-4-java && \
    wget -O "archi.tgz" "https://www.archimatetool.com/downloads/archi/archive/${ARCHI_VER}/Archi-Linux64-${ARCHI_VER}.tgz" && \
    tar zxf "archi.tgz" -C /opt/ && \
    wget -O coarchi.zip "https://www.archimatetool.com/downloads/coarchi/coArchi_${COARCHI_VER}.archiplugin" && \
    mkdir -p /home/archi/.archi/dropins && \
    unzip coarchi.zip -d /home/archi/.archi/dropins && \
    rm archi.tgz coarchi.zip && \
    chown -R archi:archi /opt/Archi /home/archi/.archi && \
    apt remove -y wget unzip && \
    apt autoremove -y && apt clean

COPY build-report.sh /app/
RUN chown archi:archi /app/build-report.sh && chmod +x /app/build-report.sh

# Switch to non-root user
USER archi

WORKDIR /app
CMD /app/build-report.sh
