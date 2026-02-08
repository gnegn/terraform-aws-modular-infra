#!/bin/bash
set -e 
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1

echo "--- Starting Setup ---"

apt-get update -y
apt-get install -y apache2 awscli git

# Copy index.html to S3 Bucket
aws s3 cp s3://${bucket_name}/index.html /var/www/html/index.html

# Get index ID
TOKEN=$(curl -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
INSTANCE_ID=$(curl -H "X-aws-ec2-metadata-token: $TOKEN" -s http://169.254.169.254/latest/meta-data/instance-id)

# Addind instance ID to index.html filename
echo "<p style='color: blue;'>Served by Instance ID: <b>$INSTANCE_ID</b></p>" >> /var/www/html/index.html
systemctl start apache2
systemctl enable apache2

echo "--- Setup Finished ---"