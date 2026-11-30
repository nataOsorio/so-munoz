#!/usr/bin/env bash
sudo find / -xdev -perm -4000 -type f 2>/dev/null | grep -v -E '^/usr/bin|^/usr/lib'
