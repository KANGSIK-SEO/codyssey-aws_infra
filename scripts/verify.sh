#!/usr/bin/env bash
# 외부 접속 검증 + 인스턴스 내 검증
set -euo pipefail

cd "$(dirname "$0")/../terraform"
PUB_IP=$(terraform output -raw public_ip)
KEY=$(grep key_pair_name terraform.tfvars | cut -d'"' -f2)

echo "=== 외부 접속 검증 ==="
echo "GET /health → $PUB_IP/health"
curl -s -o /dev/null -w "status=%{http_code} body=" http://${PUB_IP}/health
curl -s http://${PUB_IP}/health
echo ""
echo ""
echo "=== nginx 기본 페이지 ==="
curl -s http://${PUB_IP}/ | head -10

echo ""
echo "=== SSH 접속 테스트 ==="
ssh -i "${KEY}.pem" -o StrictHostKeyChecking=no ubuntu@${PUB_IP} \
  "curl -s http://localhost && systemctl is-active nginx"
