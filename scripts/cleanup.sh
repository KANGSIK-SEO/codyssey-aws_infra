#!/usr/bin/env bash
# 모든 리소스 삭제 (과금 방지)
set -euo pipefail

cd "$(dirname "$0")/../terraform"

echo "=== terraform destroy (리소스 일괄 삭제) ==="
terraform destroy -auto-approve

echo ""
echo "=== 잔여 리소스 점검 ==="
echo "[1] EC2 인스턴스 (running/stopped):"
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running,stopped" \
  --query 'Reservations[].Instances[].InstanceId' --output text || true

echo "[2] EBS 볼륨 (available 상태):"
aws ec2 describe-volumes \
  --filters "Name=status,Values=available" \
  --query 'Volumes[].VolumeId' --output text || true

echo "[3] Elastic IP:"
aws ec2 describe-addresses --query 'Addresses[].PublicIp' --output text || true

echo "[4] VPC (codyssey 태그):"
aws ec2 describe-vpcs --filters "Name=tag:Name,Values=codyssey-vpc" \
  --query 'Vpcs[].VpcId' --output text || true

echo ""
echo "=== Billing Dashboard 확인 권장 ==="
echo "https://console.aws.amazon.com/billing/home"
