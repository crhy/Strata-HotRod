#!/bin/sh
cd "/home/rhy/Strata-HotRod"
exec "/home/rhy/Strata-HotRod/.venv/bin/python" "/home/rhy/Strata-HotRod/serve/server.py" "--engine" "strata" "--config" "/home/rhy/Strata-HotRod/strata-iq3_s.json" "--port" "8080" "--open"
