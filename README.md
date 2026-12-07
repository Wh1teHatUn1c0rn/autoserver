# autoserver

[![validate](https://github.com/Wh1teHatUn1c0rn/autoserver/actions/workflows/validate.yml/badge.svg)](https://github.com/Wh1teHatUn1c0rn/autoserver/actions/workflows/validate.yml)
[![release](https://img.shields.io/github/v/release/Wh1teHatUn1c0rn/autoserver)](https://github.com/Wh1teHatUn1c0rn/autoserver/releases/latest)
[![terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.5-7B42BC)](terraform/versions.tf)
[![aws](https://img.shields.io/badge/AWS-KMS%20%7C%20GuardDuty%20%7C%20Config-FF9900)](terraform/)
[![license](https://img.shields.io/github/license/Wh1teHatUn1c0rn/autoserver)](LICENSE)

Hardened AWS provisioning with Terraform and Ansible — a web server and a database server,
encrypted at rest, monitored, patched and compliance-checked, stood up in two commands.

## Architecture

![autoserver architecture: Terraform and Ansible on your workstation and the hardened AWS resources they build](docs/architecture.drawio.svg)

The SVG carries its draw.io source, so it opens for editing in [draw.io](https://app.diagrams.net).

## What it builds

**Terraform** — a customer-managed KMS key (yearly rotation) encrypting the app S3 bucket and all
volumes, region-wide EBS encryption, GuardDuty, AWS Config with the `ENCRYPTED_VOLUMES` rule, an SSM
patch baseline, a 30-day CloudWatch log group, and two Amazon Linux 2023 instances with IMDSv2
enforced and tight security groups (SSH from your IP only). It writes the Ansible inventory for you.

**Ansible** — `setup.yml` installs Apache, and MariaDB with the anonymous users and test DB removed,
an app database and a least-privilege user; `test.yml` verifies HTTP 200, MariaDB running, and that
the app user sees only its own database.

**CI** — `terraform fmt`/`validate`, a Trivy config scan, and `ansible-lint` on every push.

## Requirements

Terraform ≥ 1.5, Ansible core ≥ 2.16, the AWS CLI, an AWS profile with rights to create the above,
and an SSH key pair (default `~/.ssh/id_ed25519.pub`).

## Usage

```bash
aws configure --profile myprofile

cd terraform
cp terraform.tfvars.example terraform.tfvars    # set admin_cidr to your IP/32, region, profile
terraform init && terraform apply

cd ../ansible
ansible-galaxy collection install -r requirements.yml
export APP_DB_PASSWORD='use-a-long-random-password'
ansible-playbook setup.yml && ansible-playbook test.yml

cd ../terraform && terraform destroy            # tear it all down when finished
```

**Notes:** this creates billable resources (two t3.micro, KMS, GuardDuty, Config) — `destroy` when
done. AWS allows one GuardDuty detector and one Config recorder per region; set
`enable_guardduty = false` / `enable_aws_config = false` if yours exist. The DB password comes from
`APP_DB_PASSWORD` (≥ 12 chars, never stored); the servers use the default VPC for SSH reachability.

## License

MIT, see [LICENSE](LICENSE).
