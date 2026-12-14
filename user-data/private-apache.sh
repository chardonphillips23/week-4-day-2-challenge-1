#!/bin/bash
# Private subnet: Apache only (packages come through the NAT gateway)
dnf install -y httpd
systemctl enable --now httpd
TOKEN=$(curl -s -X PUT http://169.254.169.254/latest/api/token -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
IP=$(curl -s -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/local-ipv4)
echo "<h1>Private Apache server</h1><p>Private IP: $IP - reachable only from inside chardon-w4-vpc</p>" > /var/www/html/index.html
