# AWS 웹 서비스 인프라 (Terraform IaC)

서울 리전(`ap-northeast-2`) + 프리티어 t3.micro + Ubuntu 22.04 + nginx.

## 구성

```
aws_infra/
├── terraform/
│   ├── main.tf                # VPC + Subnet + IGW + RT + SG + EC2
│   └── iam_policy.json        # 최소권한 IAM 정책
├── scripts/
│   ├── deploy.sh              # 풀 배포
│   ├── verify.sh              # 외부 접속 + SSH 검증
│   └── cleanup.sh             # destroy + 잔여 리소스 점검
└── docs/
    ├── architecture.md        # 다이어그램 + 트래픽 흐름
    ├── troubleshooting.md     # 2건 (SSH 불가, HTTP 응답 없음)
    └── cleanup-checklist.md   # 과금 방지 체크리스트
```

## 외부 접속 방식 (택 B)

`GET http://<퍼블릭IP>/health` → `200 OK` + `OK` 응답

`user_data` 의 nginx 설치 시 `/var/www/html/health` 파일을 자동 생성.

## 실행 흐름

```bash
# 1) IAM 사용자 생성 + iam_policy.json 부착 + Access Key 발급
# 2) AWS CLI 설정
aws configure   # 위 키 + region: ap-northeast-2

# 3) EC2 키페어 생성 (콘솔 또는 CLI)
aws ec2 create-key-pair --key-name codyssey-key \
  --query 'KeyMaterial' --output text > codyssey-key.pem
chmod 400 codyssey-key.pem

# 4) 본인 IP 확인
curl ifconfig.me   # → terraform.tfvars의 my_ip_cidr 에 X.X.X.X/32 형식으로

# 5) 배포
bash scripts/deploy.sh   # 첫 실행 시 terraform.tfvars 템플릿 생성됨
# (수정 후 다시 실행)
bash scripts/deploy.sh

# 6) 검증
bash scripts/verify.sh

# 7) 종료 (실습 후 즉시)
bash scripts/cleanup.sh
```

## 보안 그룹 정책 (최소권한)

| 포트 | 프로토콜 | Source | 용도 |
|---|---|---|---|
| 80 | TCP | 0.0.0.0/0 | HTTP 외부 접근 |
| 22 | TCP | `<my_ip>/32` | SSH (본인만) |
| out | ALL | 0.0.0.0/0 | 인터넷 OUTBOUND (apt 설치 등) |

**0-65535 전체 허용 규칙은 생성하지 않음.**

## IAM 정책 (`iam_policy.json`)

EC2 / VPC / Subnet / IGW / RT / SG 작업만 허용. **AdministratorAccess 부여 X**.
S3/RDS 등 무관한 서비스 권한 부여 X.

## 결과물 4종 (제출 요구사항 매핑)

1. **아키텍처 다이어그램** → `docs/architecture.md` (ASCII; PNG 변환 권장)
2. **외부 접속 증빙** → `verify.sh` 실행 결과 (스크린샷 첨부)
3. **트러블슈팅 보고서** → `docs/troubleshooting.md` (2건)
4. **리소스 정리 체크리스트** → `docs/cleanup-checklist.md`

## 비고 — 보너스 과제

- HTTPS: `user_data` 에 certbot 추가 + Route53/도메인 연결 가능
- Docker: `user_data` 에 docker 설치 + `docker run -p 80:80 nginx` 변경 가능
