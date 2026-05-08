# 리소스 정리 체크리스트

실습 종료 후 모든 리소스를 정리해 과금 발생을 방지합니다.

## 자동화

```bash
bash scripts/cleanup.sh
```

`terraform destroy` 후 잔여 리소스를 AWS CLI로 점검.

## 수동 점검 항목

- [ ] **EC2 인스턴스** — `terminated` 상태 확인
  - `aws ec2 describe-instances --filters "Name=instance-state-name,Values=running,stopped"`
- [ ] **EBS 볼륨** — `available` 상태 잔여 볼륨 삭제
  - `aws ec2 describe-volumes --filters "Name=status,Values=available"`
- [ ] **Elastic IP** — 할당했다면 release
  - `aws ec2 describe-addresses`
- [ ] **Internet Gateway** — VPC에서 detach 후 삭제
- [ ] **Route Table** — VPC 삭제 시 함께 정리됨
- [ ] **Subnet** — VPC 삭제 시 함께 정리됨
- [ ] **VPC** — 마지막에 삭제
- [ ] **NAT Gateway** — 생성한 경우 즉시 삭제 (시간당 과금 큼)
- [ ] **Load Balancer (ELB/ALB)** — 생성한 경우 즉시 삭제
- [ ] **RDS** — 생성한 경우 즉시 삭제 (snapshot 제외 옵션 확인)

## 최종 확인

- [ ] **Billing Dashboard** 에서 당일 청구 발생 항목이 0인지 확인
  - https://console.aws.amazon.com/billing/home

## 과금 발생이 가장 큰 항목 순 (실수 방지)

1. NAT Gateway (생성하지 마)
2. Elastic IP (인스턴스 종료 후 release 필수)
3. EBS gp3/io1 (볼륨 단독 잔존 시 시간당 청구)
4. EC2 (running 상태일 때만)
