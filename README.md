# autoserver

Terraform and Ansible that build a web server and a database server on AWS, with encryption,
monitoring, patching and compliance checks set up from the start.

![autoserver architecture](docs/architecture.drawio.svg)

## What it builds

- **Terraform**: a KMS key (rotated yearly) that encrypts the S3 bucket and every disk, GuardDuty,
  AWS Config with the encrypted-volumes rule, an SSM patch baseline, a CloudWatch log group kept for
  30 days, and two Amazon Linux 2023 servers with IMDSv2 required and SSH open only to your IP. It
  also writes the Ansible inventory.
- **Ansible**: `setup.yml` installs Apache and MariaDB, removes MariaDB's anonymous users and test
  database, and creates an app database with a user that can only use that database. `test.yml`
  checks that the web server answers, MariaDB runs, and the app user sees only its own database.

## Requirements

Terraform 1.5+, Ansible core 2.16+, the AWS CLI, an AWS profile allowed to create the resources
above, and an SSH key pair (default `~/.ssh/id_ed25519.pub`).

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

cd ../terraform && terraform destroy            # remove everything when you're done
```

This creates resources that cost money (two t3.micro servers, KMS, GuardDuty, Config), so destroy
them when you're done. AWS allows one GuardDuty detector and one Config recorder per region: if you
already have them, set `enable_guardduty = false` and `enable_aws_config = false`. The database
password comes from `APP_DB_PASSWORD` (at least 12 characters) and is never stored.

## License

MIT, see [LICENSE](LICENSE).
