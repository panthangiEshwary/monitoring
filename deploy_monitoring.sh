#!/bin/bash
set -e

echo "================================="
echo "   Monitoring Setup Started"
echo "================================="

mkdir -p /opt/monitoring
cd /opt/monitoring

echo "================================="
echo " Installing Docker & Dependencies"
echo "================================="
apt update -y
apt install -y docker.io docker-compose curl git
systemctl enable --now docker

echo "================================="
echo " Cleaning old monitoring files"
echo "================================="
rm -rf alertmanager.yml alert-rules.yml prometheus.yml docker-compose.yml deploy_monitoring.sh .env

echo "================================="
echo " Cloning Monitoring Repo"
echo "================================="
git clone https://github.com/panthangiEshwary/monitoring.git temp_repo
cp temp_repo/* .
rm -rf temp_repo

echo "================================="
echo " Detecting Server IPs"
echo "================================="
PUBLIC_IP=$(curl -s ifconfig.me)
PRIVATE_IP=$(hostname -I | awk '{print $1}')

echo "Public IP  : $PUBLIC_IP"
echo "Private IP : $PRIVATE_IP"

echo "================================="
echo " Creating .env file"
echo "================================="
cat <<EOF > .env
APP_IP=$PRIVATE_IP
NODE_EXPORTER_IP=$PRIVATE_IP
N8N_IP=$PUBLIC_IP
EOF

echo "================================="
echo " Injecting IPs into Prometheus & Alertmanager"
echo "================================="
sed -i "s|\${APP_IP}|$PRIVATE_IP|g" prometheus.yml
sed -i "s|\${NODE_EXPORTER_IP}|$PRIVATE_IP|g" prometheus.yml
sed -i "s|\${N8N_IP}|$PUBLIC_IP|g" alertmanager.yml

echo "================================="
echo " Starting Monitoring Stack"
echo "================================="
docker-compose down
docker-compose up -d --build

echo "================================="
echo " Monitoring Stack Running!"
echo "================================="

echo "Prometheus:     http://$PUBLIC_IP:9090"
echo "Alertmanager:   http://$PUBLIC_IP:9093"
echo "Grafana:        http://$PUBLIC_IP:3000"
echo "n8n:            http://$PUBLIC_IP:5678"
