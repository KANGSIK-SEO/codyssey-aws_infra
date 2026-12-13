# AWS Web Service Infrastructure (Terraform IaC)

Seoul region (`ap-northeast-2`) + free-tier t3.micro + Ubuntu 22.04 + nginx.

## Structure

```
aws_infra/
├── terraform/
│   ├── main.tf                # VPC + Subnet + IGW + RT + SG + EC2
│   └── iam_policy.json        # Least-privilege IAM policy
├── scripts/
│   ├── deploy.sh              # Full deployment
│   ├── verify.sh              # External access + SSH verification
│   └── cleanup.sh             # destroy + remaining resource check
└── docs/
    ├── architecture.md        # Diagram + traffic flow
    ├── troubleshooting.md     # 2 cases (SSH unreachable, no HTTP response)
    └── cleanup-checklist.md   # Checklist to prevent extra charges
```

## External Access Method (Option B)

`GET http://<public-IP>/health` → `200 OK` + `OK` response

When `user_data` installs nginx, it automatically creates the `/var/www/html/health` file.

## Execution Flow

```bash
# 1) Create an IAM user + attach iam_policy.json + issue an Access Key
# 2) Configure AWS CLI
aws configure   # Use the keys above + region: ap-northeast-2

# 3) Create an EC2 key pair (console or CLI)
aws ec2 create-key-pair --key-name codyssey-key \
  --query 'KeyMaterial' --output text > codyssey-key.pem
chmod 400 codyssey-key.pem

# 4) Check your own IP
curl ifconfig.me   # → put it in terraform.tfvars' my_ip_cidr as X.X.X.X/32

# 5) Deploy
bash scripts/deploy.sh   # On the first run, a terraform.tfvars template is generated
# (run again after editing it)
bash scripts/deploy.sh

# 6) Verify
bash scripts/verify.sh

# 7) Tear down (immediately after the exercise)
bash scripts/cleanup.sh
```

## Security Group Policy (Least Privilege)

| Port | Protocol | Source | Purpose |
|---|---|---|---|
| 80 | TCP | 0.0.0.0/0 | External HTTP access |
| 22 | TCP | `<my_ip>/32` | SSH (self only) |
| out | ALL | 0.0.0.0/0 | Internet OUTBOUND (apt installs, etc.) |

**No rule allowing the full 0-65535 range is created.**

## IAM Policy (`iam_policy.json`)

Only allows EC2 / VPC / Subnet / IGW / RT / SG operations. **AdministratorAccess is NOT granted.**
No permissions are granted for unrelated services such as S3/RDS.

## 4 Deliverables (Mapped to Submission Requirements)

1. **Architecture diagram** → `docs/architecture.md` (ASCII; PNG conversion recommended)
2. **External access evidence** → the output of running `verify.sh` (attach a screenshot)
3. **Troubleshooting report** → `docs/troubleshooting.md` (2 cases)
4. **Resource cleanup checklist** → `docs/cleanup-checklist.md`

## Notes — Bonus Tasks

- HTTPS: certbot can be added to `user_data` + connected to Route53/a domain
- Docker: docker can be installed in `user_data` + changed to `docker run -p 80:80 nginx`
