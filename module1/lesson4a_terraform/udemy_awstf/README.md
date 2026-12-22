# Udemy "Terraform on AWS with SRE & IaC DevOps" (Kalyan Reddy Daida) · Section 2 (videos 10–16) + Section 3

Week 9 code-along, run 2026-12-22 in **eu-west-1** with the `seirfoundations` profile. Course source: [stacksimplify/terraform-on-aws-ec2](https://github.com/stacksimplify/terraform-on-aws-ec2) folders `02-Terraform-Basics` and `03-Terraform-Settings-Providers-Resources`. Changes from the course: my profile, Ireland instead of us-east-1, and the current Amazon Linux 2023 AMI (`ami-01552ab9e4036d558`, from SSM), so the user-data script uses `dnf` instead of `yum`.

| Folder | Lectures | What ran | Result | Log |
|---|---|---|---|---|
| `s2_command_basics/` | S2 Steps 06–08 (videos 10–12): workflow, AMI + region, core commands | init → validate → fmt -check → plan -out → apply → state list / show → destroy | 1 added (t3.micro `awstf-s2-ec2demo`, running) → 1 destroyed, empty state | [`s2_run.log`](s2_command_basics/s2_run.log) |
| `s2_language_syntax/` | S2 Steps 09–12 (videos 13–16): syntax, arguments vs meta-arguments vs attributes, top-level blocks | The course's sample file, read only (it points at the instructor's backend, so it isn't meant to be applied) | Notes below | [`top-level-blocks-samples.tf`](s2_language_syntax/top-level-blocks-samples.tf) |
| `s3_settings_providers_resources/` | S3 Steps 01–08: settings block, provider block, EC2 resource with user data, state basics, clean-up | init → validate → plan -out → apply → state list → instance status + user data check → plan (no changes) → destroy | 1 added ("EC2 Demo") → plan "No changes" → 1 destroyed, empty state | [`s3_run.log`](s3_settings_providers_resources/s3_run.log) |

No state, `.terraform/`, lock files or plan files are committed. Account numbers in the logs are masked. Screenshots: [`Udemy_AWSTF_Sections2-3.jpg`](../screenshots/Udemy_AWSTF_Sections2-3.jpg) (Section 2, videos 10–16 checked) and [`Udemy_AWSTF_Sections2-3b.jpg`](../screenshots/Udemy_AWSTF_Sections2-3b.jpg) (Section 3, 8/8).

## What I took from it

- **Top-level blocks:** `terraform` (settings: required_version, required_providers, backend), `provider`, `resource`, `variable`, `output`, `locals`, `data`, `module`.
- **Arguments vs meta-arguments vs attributes:** arguments configure a resource (`ami`, `instance_type`); meta-arguments work on any resource (`count`, `for_each`, `depends_on`, `provider`, `lifecycle`); attributes are values the provider returns after create (`public_ip`, `id`).
- **Settings block:** `required_version = ">= 1.6"` pins the CLI; `version = ">= 5.0"` pins the AWS provider; the lock file records the exact provider version.
- **Desired vs current state:** the `.tf` files are the desired state; `terraform.tfstate` records what exists. After apply, `terraform plan` said "No changes", which means the two match.
- **Gotcha:** the instance sits in the default VPC's default security group, which only allows traffic from itself, so the user-data web page isn't reachable from the internet without a security group rule on port 80. That comes later in the course (Section 7).
