#!/bin/bash
# Public subnet: Apache + Dojo Jump game
dnf install -y httpd git
systemctl enable --now httpd
git clone --depth 1 https://github.com/codeplatoon-devops/dojo-jump.git /tmp/dojo-jump
cp -r /tmp/dojo-jump/index.html /tmp/dojo-jump/main.js /tmp/dojo-jump/style.css /var/www/html/
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
echo "public-dojo-web ok - private IP $IP" > /var/www/html/health.txt
