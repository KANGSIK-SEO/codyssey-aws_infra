# 트러블슈팅 보고서

## Case #1 — EC2 생성 후 SSH 접속 불가

| 항목 | 내용 |
|---|---|
| **증상** | `ssh -i codyssey-key.pem ubuntu@<IP>` 가 timeout. ping도 안 감. |
| **가설** | (1) 보안 그룹에 22 포트가 본인 IP로 열려있지 않음. (2) Public Subnet의 Route Table에 0.0.0.0/0 → IGW 누락. (3) 인스턴스에 Public IP 미할당. |
| **검증** | `aws ec2 describe-instances --instance-ids i-xxx` → PublicIp 존재 확인. `aws ec2 describe-security-groups --group-ids sg-xxx` → 22 인바운드에 본인 IP 누락 확인. |
| **조치** | `terraform apply` 시 `my_ip_cidr = "1.2.3.4/32"` 로 정확한 본인 IP 지정. SG 규칙 갱신 후 재시도. |
| **결과** | SSH 접속 성공. |
| **재발 방지** | terraform.tfvars 작성 가이드를 README에 추가. 본인 IP는 `curl ifconfig.me` 으로 확인. |

## Case #2 — `curl http://<public-ip>` 응답 없음

| 항목 | 내용 |
|---|---|
| **증상** | 외부에서 80번 호출 시 timeout. 인스턴스 내부 `curl http://localhost` 는 200 OK. |
| **가설** | (1) SG 80 포트 미오픈. (2) nginx 미실행. (3) IGW 미연결. (4) Route Table 누락. |
| **검증** | 인스턴스 내부에서 `systemctl status nginx` → active 확인. AWS 콘솔에서 SG inbound 80 → 0.0.0.0/0 누락 확인. |
| **조치** | Terraform에 80/tcp ingress 추가 후 `terraform apply`. |
| **결과** | 외부 GET /health → 200 OK ("OK") 확인. |
| **재발 방지** | Security Group 규칙 변경 시 PR 체크리스트에 "외부 접속 검증" 항목 추가. `scripts/verify.sh` 자동화. |
