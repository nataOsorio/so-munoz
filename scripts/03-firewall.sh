#!/usr/bin/env bash
sudo apt install -y ufw
sudo ufw allow ssh
sudo ufw --force enable
