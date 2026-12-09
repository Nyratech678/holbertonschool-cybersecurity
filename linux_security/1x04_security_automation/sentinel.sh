#!/bin/bash
[ -f "sentinel.conf" ] && source sentinel.conf && [ -n "$SERVICES" ] && [ -n "$FILES_TO_WATCH" ] || exit 1