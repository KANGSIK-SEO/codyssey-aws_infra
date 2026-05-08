# 아키텍처 다이어그램

(`docs/architecture.png` 또는 PDF로 export 권장 — draw.io / excalidraw / mermaid 사용)

## ASCII 다이어그램

```
                 ┌──────────────┐
                 │   Internet   │
                 └──────┬───────┘
                        │
                ┌───────▼────────┐
                │ Internet GW    │
                └───────┬────────┘
                        │
        ┌───────────────┴────────────────┐
        │ VPC (10.0.0.0/16)              │
        │                                │
        │  ┌─────────────────────────┐   │
        │  │ Public Subnet           │   │
        │  │ (10.0.1.0/24)           │   │
        │  │                         │   │
        │  │   ┌─────────────────┐   │   │
        │  │   │ EC2 t3.micro    │   │   │
        │  │   │ Ubuntu 22.04    │   │   │
        │  │   │ + nginx         │   │   │
        │  │   │ Public IP: x.x.x│   │   │
        │  │   └─────────────────┘   │   │
        │  │                         │   │
        │  │   Security Group:       │   │
        │  │   • 80/tcp ← 0.0.0.0/0  │   │
        │  │   • 22/tcp ← my IP only │   │
        │  └─────────────────────────┘   │
        │                                │
        │  Route Table: 0.0.0.0/0 → IGW  │
        └────────────────────────────────┘

  IAM 사용자/Role: terraform-deployer
  - Policy: codyssey-iam-policy.json (EC2/VPC/SG 최소권한만)
  - Admin 권한 부여 X
```

## 트래픽 흐름

1. 사용자가 `http://<public-ip>/health` 호출
2. Internet → Internet Gateway → Public Subnet → EC2
3. Security Group이 80/tcp 허용 → nginx 도달
4. nginx가 `/var/www/html/health` 응답 ("OK")
5. 응답 역경로

## 보안 원칙

| 원칙 | 적용 |
|---|---|
| 최소권한 (Security Group) | 80은 전체, 22는 본인 IP만, 0-65535 전체 개방 X |
| 최소권한 (IAM) | EC2/VPC/SG 액션만, AdministratorAccess 부여 X |
| 루트 계정 비사용 | 별도 IAM 사용자로만 콘솔 접근 |
| 키 페어 안전 보관 | .pem 파일 권한 400 |
