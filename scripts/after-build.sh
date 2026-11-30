#!/bin/sh
# Waits for the sfos-hal build container to exit, then resumes the KDE indexer.
while podman container exists sfos-hal; do sleep 60; done
balooctl6 resume
echo "$(date) build container gone; $(tail -3 ~/sailfish/hadk/hybris-hal.log | tr "\n" " ")" >> ~/sailfish/build-history.log
