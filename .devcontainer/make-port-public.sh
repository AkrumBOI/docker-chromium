#!/usr/bin/env bash

docker compose up -d

(
  for attempt in $(seq 1 60); do
    if [ -n "${GH_PORT_TOKEN:-}" ] && \
       GH_TOKEN="$GH_PORT_TOKEN" gh codespace ports visibility 3000:public \
       -c ideal-eureka-v6g94vwg975jhpr77; then
      echo "Chromium port 3000 is public."
      exit 0
    fi

    sleep 10
  done

  echo "Timed out waiting to make port 3000 public."
) >/tmp/make-port-public.log 2>&1 &
