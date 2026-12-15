#!/bin/bash
traceroute -n "$1" | grep -v "traceroute" | wc -l