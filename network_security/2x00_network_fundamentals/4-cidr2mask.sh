#!/bin/bash
b=$(printf "%${1}s" | tr ' ' '1')$(printf "%$((32 - $1))s" | tr ' ' '0'); printf "%d.%d.%d.%d\n" $(echo "ibase=2; ${b:0:8}; ${b:8:8}; ${b:16:8}; ${b:24:8}" | bc)
