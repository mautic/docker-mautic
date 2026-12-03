#!/bin/bash

/startup/wait_for_mautic_install.sh

# supervisord stops gracefully on SIGTERM, SIGINT and SIGQUIT, but ignores SIGWINCH,
# which is the apache flavour's stop signal. Run it as a child and pass any of these
# on as SIGTERM, so the worker stops gracefully in both flavours.
supervisord -c /etc/supervisor/conf.d/supervisord.conf &
pid=$!
trap 'kill -TERM "$pid" 2>/dev/null' TERM INT QUIT WINCH

# wait returns early when a trapped signal arrives, so wait until supervisord has exited.
status=0
while kill -0 "$pid" 2>/dev/null; do
  wait "$pid"
  status=$?
done
exit "$status"
