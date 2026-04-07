#!/bin/bash

# ===============================
# Setup automatico bCNC + seriale
# ===============================

VTTY0="/tmp/ttyV0"
VTTY1="/tmp/ttyV1"

# Lancia socat solo se non esistono già le porte
if [ ! -e "$VTTY0" ] || [ ! -e "$VTTY1" ]; then
    echo "Creating virtual serial ports with socat..."
    socat -d -d \
        pty,raw,echo=0,link=$VTTY0,mode=666 \
        pty,raw,echo=0,link=$VTTY1,mode=666 &
    SOCAT_PID=$!
    sleep 1
else
    echo "Virtual serial ports already exist."
    SOCAT_PID=""
fi

REAL_PTY0=$(readlink -f $VTTY0)
echo "---> Virtual serial $VTTY0 points to $REAL_PTY0"

REAL_PTY1=$(readlink -f $VTTY1)
echo "---> Virtual serial $VTTY1 points to $REAL_PTY1"

chmod 666 $REAL_PTY0

# Verifica che DISPLAY sia settato
if [ -z "$DISPLAY" ]; then
    echo "ERROR: DISPLAY is not set. Are you running in a graphical session?"
    exit 1
fi
echo "Using DISPLAY=$DISPLAY"

# Abilita accesso X per container locali
xhost +local:docker 2>/dev/null || xhost +local: 

# Avvia Docker con X forwarding corretto
docker run -it --rm \
    --privileged \
    -e DISPLAY="$DISPLAY" \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -v $HOME/.Xauthority:/root/.Xauthority:ro \
    -v ~/bCNC:/home/cncuser/.bCNC \
    -v ~/projects:/home/cncuser/projects \
    -v /dev/pts:/dev/pts \
    bcnc bash -c "echo 'Use this serial port inside bCNC: $REAL_PTY0' && exec python3 -m bCNC"

# Ferma socat se era stato lanciato dallo script
if [ -n "$SOCAT_PID" ]; then
    echo "Stopping socat..."
    kill $SOCAT_PID
fi