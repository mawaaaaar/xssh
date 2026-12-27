#!/bin/bash
source /app/config.sh || exit $?

service ssh start || exit $?
service nginx start || exit $?

echo "set ngrok token: $NGROK_TOKEN"
ngrok authtoken "$NGROK_TOKEN" || exit $?
echo "start ngrok service"
ngrok tcp 22 --log=stdout > ngrok.log
