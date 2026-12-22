# Route53 DNS Management

Route53 호스트 존 및 ExternalDNS / cert-manager 용 IAM 리소스를 관리합니다.

## 관리 리소스

- Route53 호스트 존: `haulrest.me`, `tinyclover.com`, `batorment.com`
- Route53 A record: `batorment.com` (OKE gateway)
- Route53 MX and TXT records: `tinyclover.com` (ImprovMX email forwarding, SPF, Google site verification)
- IAM User `dns-manager-user` (+ 정책, Access Key)

## 장기 AWS Access Key 사용 배경

EKS는 개인 환경에서 운용하기에 비용 부담이 있어, Kubernetes 클러스터는 맥 미니와 OKE에서 운영합니다.
AWS 외부의 ExternalDNS와 cert-manager가 Route53을 관리해야 하므로 전용 IAM User의 장기 Access Key를 사용합니다.

Access Key는 GitLab CI/CD Variables에서 관리하고, External Secrets Operator(ESO)를 통해 Kubernetes Secret으로 동기화합니다. 저장소나 매니페스트에는 실제 자격 증명을 커밋하지 않습니다.

실제 ExternalDNS, cert-manager 및 ESO 구성은 [BeaverHouse/cicd](https://github.com/BeaverHouse/cicd)에서 확인할 수 있습니다.

## 사전 준비

### 1. AWS CLI 프로파일

AWS CLI가 없다면 설치합니다.

```bash
brew install awscli
```

관리자 권한 IAM User의 Access Key로 `personal` 프로파일을 설정합니다.

```bash
aws configure --profile personal
aws sts get-caller-identity --profile personal
```

### 2. Postgres Backend (Supabase)

state는 Postgres backend에 저장합니다.[^1]

연결 문자열은 Supabase 대시보드 **Connect**의 **Session pooler** 값을 씁니다. IPv4로 접속되면서 Terraform state 잠금도 유지되는 연결은 이것뿐입니다.

- Direct connection은 IPv4 add-on이 없으면 IPv6로만 열려, IPv6 경로가 없는 네트워크에서는 `no route to host`로 실패합니다.[^2]
- Transaction pooler는 IPv4로 열리지만, Terraform이 state 잠금에 쓰는 세션 단위 advisory lock을 유지하지 못합니다.

```bash
export PG_CONN_STR="postgres://username:password@hostname:port/database?sslmode=require"
```

## 배포

```bash
terraform init
terraform plan
terraform apply
```

## 출력

```bash
terraform output dns_manager_access_key_id
terraform output dns_manager_secret_access_key  # sensitive
```

ExternalDNS / cert-manager Secret에 위 값을 주입해 사용합니다.

[^1]: https://developer.hashicorp.com/terraform/language/backend/pg
[^2]: https://supabase.com/docs/guides/troubleshooting/supabase--your-network-ipv4-and-ipv6-compatibility-cHe3BP
