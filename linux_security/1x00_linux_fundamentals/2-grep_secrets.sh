#!/bin/bash
grep -RL "password =" "$1" 2>/dev/null
