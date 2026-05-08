#!/usr/bin/env bash
# 풀 배포 스크립트
set -euo pipefail

cd "$(dirname "$0")/../terraform"

if [ ! -f terraform.tfvars ]; then
  cat > terraform.tfvars <<'EOF'
my_ip_cidr    = "X.X.X.X/32"   # 본인 IP/32 로 교체
key_pair_name = "codyssey-key" # 콘솔에서 만든 키페어 이름
EOF
  echo "[안내] terraform.tfvars 가 생성됐습니다. 본인 IP / key_pair_name 채우고 다시 실행하세요."
  exit 1
fi

terraform init
terraform plan -out=plan.bin
terraform apply plan.bin

echo ""
echo "=== 배포 완료 ==="
terraform output
