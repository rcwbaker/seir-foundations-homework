# Lesson 7 — Terraform Fundamentals: Lab 1 (Auth Test) + Lab 2 (VPC)

**Student:** Ronnie Baker  
**Assigned:** Class 8, Tue 12/1/26 (Terraform Labs 1–2) and Sat 12/5/26 (full init → validate → plan → apply → destroy cycle on a VPC)  
**Region:** us-east-1 · **Terraform:** v1.16.6 · **AWS provider:** ~> 5.0  
**Completed:** 2026-12-08

## Files

| File | What it does |
|------|--------------|
| [`0-auth.tf`](0-auth.tf) | Provider block only (us-east-1). Proves Terraform can authenticate with my AWS CLI credentials. |
| [`1-vpc.tf`](1-vpc.tf) | One `aws_vpc` resource. Final state of the file after the CIDR change (10.194.0.0/16, `ronnie-vpc-renamed`). |
| [`logs/`](logs) | Output of every command, in order (account ID redacted). |

`.terraform/`, `.terraform.lock.hcl`'s cache and `terraform.tfstate` are never deleted by hand while resources exist — they map the code to the real infrastructure. State files are kept out of Git with [`.gitignore`](.gitignore).

## Lab 1 — Authentication test

Only `0-auth.tf` in the folder (Terraform runs every `.tf` file in the folder).

| Step | Log | Result |
|------|-----|--------|
| `terraform init` | [01](logs/01-init.txt) | Provider downloaded, `.terraform/` + lock file created |
| `terraform validate` | [02](logs/02-validate.txt) | `Success! The configuration is valid.` |
| `terraform plan` | [03](logs/03-plan-auth.txt) | `No changes.` |
| `terraform apply` | [04](logs/04-apply-auth.txt) | **`Apply complete! Resources: 0 added, 0 changed, 0 destroyed.`** → authentication works |

## Lab 2 — Deploy, modify and destroy a VPC

Added `1-vpc.tf` to the same folder. CIDR `10.193.0.0/16` matches my Lesson 4 network design.

| Step | Log | Result |
|------|-----|--------|
| validate + plan | [05](logs/05-validate-vpc.txt), [06](logs/06-plan-vpc.txt) | `Plan: 1 to add, 0 to change, 0 to destroy.` |
| **Deploy** — `terraform apply` | [07](logs/07-apply-vpc.txt) | `Resources: 1 added` → `vpc-079e1a7113f3780ee`, confirmed with the AWS CLI: `10.193.0.0/16  ronnie-vpc` ([07b](logs/07b-console-check.txt)) |
| **Change the Name tag** (`ronnie-vpc` → `ronnie-vpc-renamed`) | [08](logs/08-plan-tag.txt), [09](logs/09-apply-tag.txt) | `Plan: 0 to add, 1 to change, 0 to destroy.` Tags are mutable, so Terraform updated the VPC **in place** — same ID ([09b](logs/09b-id-check.txt)) |
| **Change the CIDR** (`10.193.0.0/16` → `10.194.0.0/16`) | [10](logs/10-plan-cidr.txt), [11](logs/11-apply-cidr.txt) | `must be replaced` · `Plan: 1 to add, 0 to change, 1 to destroy.` A VPC's CIDR can't be changed, so Terraform **destroyed the old VPC and created a new one** — new ID `vpc-04424b3b763c25775` ([11b](logs/11b-id-check.txt)) |
| **Destroy** — `terraform destroy` | [12](logs/12-destroy.txt) | `Destroy complete! Resources: 1 destroyed.` AWS CLI shows 0 of my VPCs left ([12b](logs/12b-verify.txt)); state is empty → no charges |

## What I learned

1. Terraform is **folder-based**: it reads every `.tf` file in the working directory, which is why Lab 1 ran with only `0-auth.tf` present.
2. The workflow is always **init → validate → plan → apply**, and `plan` tells you exactly what will happen before anything changes.
3. **Mutable vs immutable attributes:** a tag change is `~ update in-place` (ID kept); a CIDR change is `-/+ must be replaced` (ID changes). Read the plan before typing yes — a replacement on a real VPC would take everything in it down.
4. `terraform destroy` removes **everything in the folder's state**, not one resource.
5. One change at a time: change one thing, validate, plan, apply, then the next — no "wall of errors."

## Subnetting homework re-check (Theo's 12/1 rules)

Theo asked everyone to redo last week's subnet homework so that **every private subnet ends in 0 in the fourth octet** and **the second octet stays the same** across the VPC. My [Lesson 4 design](../lesson4_vpc/network_architecture_RonnieBaker.txt) already follows both rules:

| Tier | AZ a | AZ b | AZ c |
|------|------|------|------|
| Public | 10.**193**.1.**0**/24 | 10.**193**.2.**0**/24 | 10.**193**.3.**0**/24 |
| Private 1 | 10.**193**.11.**0**/24 | 10.**193**.12.**0**/24 | 10.**193**.13.**0**/24 |
| Private 2 | 10.**193**.21.**0**/24 | 10.**193**.22.**0**/24 | 10.**193**.23.**0**/24 |

Second octet is 193 everywhere and every subnet ID ends in .0, so no changes were needed.
