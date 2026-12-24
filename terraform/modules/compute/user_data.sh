#!/bin/bash
dnf install -y nginx
INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)
echo "<h1>Served by instance: $INSTANCE_ID</h1>" > /usr/share/nginx/html/index.html
systemctl enable nginx
systemctl start nginx
