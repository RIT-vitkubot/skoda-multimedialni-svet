# Wine 5.0 (Debian 11): newer Wine (8, 11) crashes in this CD's ToolBook 5
# runtime (16-bit dialog subclassing) or shows only a black screen.
FROM ghcr.io/linuxserver/baseimage-kasmvnc:amd64-debianbullseye-3134895c-ls28

ENV TITLE="Multimediální svět Škoda auto" \
    WINEPREFIX=/config/wine \
    WINEARCH=win32 \
    WINEDEBUG=-all

# Debian 11 is EOL -> archive.debian.org; the base image's extra repos are dead.
RUN rm -f /etc/apt/sources.list.d/* && \
    printf 'deb http://archive.debian.org/debian bullseye main\ndeb http://archive.debian.org/debian-security bullseye-security main\n' > /etc/apt/sources.list && \
    dpkg --add-architecture i386 && apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      wine wine32 libwine:i386 fonts-wine \
      libgl1-mesa-dri:i386 libglu1-mesa:i386 \
      libpulse0:i386 libasound2-plugins:i386 \
      fonts-dejavu-core xdotool x11-utils \
      p7zip-full ffmpeg xterm python3 curl && \
    apt-get clean && rm -rf /var/lib/apt/lists/* && \
    # fixed 800x600 screen (the CD's native resolution)
    sed -i 's/-geometry 1024x768/-geometry 800x600/' /etc/s6-overlay/s6-rc.d/svc-kasmvnc/run && \
    # no window decorations, every window at 0,0
    sed -i 's#^<applications>#<applications>\n<application class="*"><decor>no</decor><position force="yes"><x>0</x><y>0</y></position></application>#' /etc/xdg/openbox/rc.xml

COPY root/ /
RUN chmod +x /usr/local/bin/skoda-start /usr/local/bin/skoda-prepare-cd
