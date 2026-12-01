# autoserver

[![validate](https://github.com/Wh1teHatUn1c0rn/autoserver/actions/workflows/validate.yml/badge.svg)](https://github.com/Wh1teHatUn1c0rn/autoserver/actions/workflows/validate.yml)
[![release](https://img.shields.io/github/v/release/Wh1teHatUn1c0rn/autoserver)](https://github.com/Wh1teHatUn1c0rn/autoserver/releases/latest)
[![terraform](https://img.shields.io/badge/Terraform-%E2%89%A5%201.5-7B42BC)](terraform/versions.tf)
[![ansible](https://img.shields.io/badge/Ansible-lint%20clean-EE0000)](ansible/)
[![aws](https://img.shields.io/badge/AWS-KMS%20%7C%20GuardDuty%20%7C%20Config-FF9900)](terraform/)
[![license](https://img.shields.io/github/license/Wh1teHatUn1c0rn/autoserver)](LICENSE)

Hardened AWS server provisioning with Terraform and Ansible: a web server and a database server,
encrypted at rest, monitored, patched and checked by AWS Config, configured end to end in two commands.

## What it builds

**Terraform (`terraform/`)**

- **Encryption:** a customer-managed KMS key with yearly rotation.
  - The application S3 bucket uses it (KMS, versioned, all public access blocked).
  - Both servers' root volumes, and a separate encrypted data volume on the database server, use it too.
  - EBS encryption is switched on by default for the whole region.
- **Threat detection:** a GuardDuty detector.
- **Compliance:** AWS Config with a recorder, a delivery bucket, and the managed `ENCRYPTED_VOLUMES` rule that flags any unencrypted volume.
- **Patching:** an SSM Patch Manager baseline for Amazon Linux 2023 (security patches, critical and important, approved after 7 days). Both servers are in its patch group and carry the SSM instance role.
- **Logs:** a CloudWatch log group with 30-day retention.
- **Servers:** two Amazon Linux 2023 instances with IMDSv2 enforced.
  - The web server accepts HTTP from anywhere and SSH only from your IP.
  - The database server accepts MySQL only from the web server's security group and SSH only from your IP.
- **Inventory:** `ansible/inventory.yml` is generated with the new servers' addresses.

**Ansible (`ansible/`)**

- `setup.yml`:
  - Installs Apache on the web server.
  - Installs MariaDB on the database server and removes the anonymous users and test database.
  - Creates an application database and a user that can only reach that database.
- `test.yml`:
  - Checks that the web page answers with HTTP 200 and that MariaDB is running.
  - Checks that the application user can log in and sees only its own database.

**CI (`.github/workflows/validate.yml`)**

On every push, GitHub Actions runs:
- `terraform fmt -check` and `terraform validate`
- a Trivy configuration scan of the Terraform code
- Ansible syntax checks and `ansible-lint`

## Requirements

- Terraform 1.5 or later, Ansible core 2.16 or later, and the AWS CLI.
- An AWS account and a CLI profile with rights to create the resources above.
- An SSH key pair. The default is `~/.ssh/id_ed25519.pub`.

## Usage

```bash
# 1. AWS credentials
aws configure --profile myprofile
aws sts get-caller-identity --profile myprofile

# 2. Infrastructure
cd terraform
cp terraform.tfvars.example terraform.tfvars    # set admin_cidr to your IP/32, region and profile
terraform init
terraform plan
terraform apply

# 3. Server configuration (the inventory was written by Terraform)
cd ../ansible
ansible-galaxy collection install -r requirements.yml
export APP_DB_PASSWORD='use-a-long-random-password'
ansible-playbook setup.yml
ansible-playbook test.yml

# 4. Tear everything down when finished
cd ../terraform && terraform destroy
```

## Notes

- **Running cost:** this creates billable resources (two t3.micro instances, a KMS key, GuardDuty and AWS Config). Run `terraform destroy` when you are done.
- **Existing detector or recorder:** AWS allows one GuardDuty detector and one Config recorder per region. If your account already has them, set `enable_guardduty = false` or `enable_aws_config = false`.
- **No stored secrets:** the database password comes from the `APP_DB_PASSWORD` environment variable, and the playbook refuses to run without one of at least 12 characters. For teams, move it into `ansible-vault`.
- **Default VPC:** the servers live in the default VPC, so Ansible can reach them over SSH from your IP. For production, put the database in a private subnet and connect through SSM Session Manager or a bastion host.
- **Checked on every push:** GitHub Actions runs `terraform fmt` and `terraform validate`, a Trivy scan of the Terraform (report only, because the web tier is public by design), and Ansible syntax checks with `ansible-lint`.

## License

MIT, see [LICENSE](LICENSE).
