# Module 1, Lesson 4A: Terraform (Weeks 8 and 9)

Ronnie Baker · SEIR Foundations Class 8 · Region **eu-west-1 (Ireland)** · Time zone **CST (UTC−6)**

Notes: [lesson4a_notes.md](lesson4a_notes.md) · Week 7: [module1/lesson4_vpc](../lesson4_vpc/) · Account numbers are masked as `XXXXXXXXXXXX` in every screenshot and file.

## Week 9 checklist

| Item | Status | Evidence |
|---|---|---|
| Terraform prerequisite check | ✅ Done 2026-12-09 | `screenshots/tf_prereq_check.jpg` |
| Class lab rebuild, files 0–1 (`aws_vpc.app1`, 10.32.0.0/16) | ✅ Done 2026-12-09 | `tf_apply.jpg`, `tf_vpc_console.jpg` |
| Class 5 lab: bootstrap (5) | ✅ | `tf_bootstrap.jpg` |
| Class 5 lab: migrate to S3 (head-object exit 0) | ✅ | `tf_migrate.jpg` |
| Class 5 lab: network (17 added / 18 in state) | ✅ | `tf_network_apply.jpg`, `tf_network_console.jpg`, `network-plan-1796815062.txt` |
| Class 5 lab: reviewed destroy (18), NAT + EIP gone, bucket kept | ✅ | `tf_destroy.jpg` |
| BAM_8.1 (required): own VPC in `bam8_mine` | ✅ | `BAM_8.1.jpg` |
| 21 runs (run01–run21, 10.193 → 10.213, max 7/day) | ⏳ Batches Dec 10, 11, 12 | `runs/runNN/` (table below) |
| Terraform interview quiz | ⏳ To answer | `terraform_interview_RonnieBaker.txt` |
| Udemy TF Cert Sections 3–4, Udemy AWS TF Section 2 (videos 10–16) + 3 | ⏳ To watch/code along | `Udemy_TFCert_Sections3-4.jpg`, `Udemy_AWSTF_Sections2-3.jpg` |
| Maarek SAA Sections 12 and 13 quizzes | ⏳ To take | `Maarek_Section12_quiz.jpg`, `Maarek_Section13_quiz.jpg` |
| Week 7 BAM_7.1–7.7 (now required) | ⏳ Open | Week 7 folder; BAM_7.5 teardown ticket due **Dec 22, 2026** |
| BAM_9.1, 9.6, 9.7 (extra credit) | ✅ | `BAM_9.1.jpg`, `BAM_9.6.jpg`, `BAM_9.7.jpg`, `BAM_9.7_destroy.jpg` |
| BAM_9.2 (extra credit) | ⏳ Code ready (plans 24 to add) | `bam9/bam9.2_nat_per_az/` |
| BAM_9.3, 9.4, 9.5 (extra credit) | ⏳ Scripts written, not yet run | `bam9/bam9.3_run_lab/`, `bam9/bam9.4_change_control/`, `bam9/bam9.5_approval_gate/` |

**Week 7:** already submitted in [module1/lesson4_vpc](../lesson4_vpc/) (VPC 10.193.0.0/16, 9 subnets, 3 EC2 instances serving port 80). Nothing changed there this week; the BAM_7.x extra credit is still open.

## Evidence: prerequisite check

| Date | Time | AWS CLI | Configured | Authenticated | Terraform | TheoWAF folder | .gitignore | Screenshot |
|---|---|---|---|---|---|---|---|---|
| 2026-12-09 | 04:25:48 CST | aws-cli/2.38.1 ✅ | ✅ | ✅ (IAM user AWSCLI) | v1.17.3 ✅ (upgraded from 1.16.6 by the script) | ✅ | ✅ downloaded | `tf_prereq_check.jpg` |

## Evidence: class lab, files 0 and 1

| Date | Time zone | Region | VPC ID | CIDR | Terraform | AWS provider | Plan | Apply result | Screenshots |
|---|---|---|---|---|---|---|---|---|---|
| 2026-12-09 04:26 | CST | eu-west-1 | `vpc-05b1409364718ed92` | 10.32.0.0/16 | v1.17.3 | hashicorp/aws v3.76.1 | 1 to add | Apply complete! 1 added | `tf_apply.jpg`, `tf_vpc_console.jpg` (same VPC ID) |

## Evidence: class 5 lab (remote state, outputs, subnets, IGW, NAT, routes)

| Step | Time (CST) | Result | Screenshot |
|---|---|---|---|
| Outputs (`outputs.tf`) | 05:14 | `vpc_id`, `vpc_cidr` added, 0 resources changed | |
| Bootstrap (`bootstrap_state/`) | 05:14 | 5 added: bucket `seir-tfstate-XXXXXXXXXXXX-ronniebaker`, versioning Enabled, public access block, AES256 encryption, `class5/` marker | `tf_bootstrap.jpg` |
| Migrate (`init -migrate-state`) | 05:16 | State copied to `s3://…/class5/terraform.tfstate`; head-object **exit 0**; state list = `aws_vpc.app1`; plan exit code **0** | `tf_migrate.jpg` |
| Network (files 2–5) | 05:17 | Plan 17 to add (saved as `network-plan-1796815062.txt`); **17 added, 18 in state** | `tf_network_apply.jpg`, `tf_network_console.jpg` |
| Reviewed destroy | 05:24 (prompt answered 05:35) | Plan 18 to destroy; **18 destroyed**; NAT `nat-0c08206880ad7d1ff` = deleted; Elastic IPs left: 0; bucket kept | `tf_destroy.jpg` |

No `-force-copy`, `-reconfigure`, `state push`, `import`, or state deletion was used.

## Evidence: BAM_8.1 (required)

| Folder | Resource | VPC ID | CIDR | Owner tag | Destroy | State after | Screenshot |
|---|---|---|---|---|---|---|---|
| `bam8_mine` | `aws_vpc.mine` | `vpc-0fc2e23b7a3c09013` | 10.193.0.0/16 | Chewbacca | Destroy complete! 1 destroyed | empty | `BAM_8.1.jpg` |

## Evidence: 21 runs

Separate `class5_21runs` folder, files 0–5 only, local state. Each plan must be 18 to add, 0 to change, 0 to destroy; each destroy 18 destroyed. Max 7 runs per calendar day.

| Run | CIDR | Date | Plan file | Plan | Destroy | Resource map |
|---|---|---|---|---|---|---|
| run01 | 10.193.0.0/16 | Dec 10 | | | | |
| run02 | 10.194.0.0/16 | Dec 10 | | | | |
| run03 | 10.195.0.0/16 | Dec 10 | | | | |
| run04 | 10.196.0.0/16 | Dec 10 | | | | |
| run05 | 10.197.0.0/16 | Dec 10 | | | | |
| run06 | 10.198.0.0/16 | Dec 10 | | | | |
| run07 | 10.199.0.0/16 | Dec 10 | | | | |
| run08 | 10.200.0.0/16 | Dec 11 | | | | |
| run09 | 10.201.0.0/16 | Dec 11 | | | | |
| run10 | 10.202.0.0/16 | Dec 11 | | | | |
| run11 | 10.203.0.0/16 | Dec 11 | | | | |
| run12 | 10.204.0.0/16 | Dec 11 | | | | |
| run13 | 10.205.0.0/16 | Dec 11 | | | | |
| run14 | 10.206.0.0/16 | Dec 11 | | | | |
| run15 | 10.207.0.0/16 | Dec 12 | | | | |
| run16 | 10.208.0.0/16 | Dec 12 | | | | |
| run17 | 10.209.0.0/16 | Dec 12 | | | | |
| run18 | 10.210.0.0/16 | Dec 12 | | | | |
| run19 | 10.211.0.0/16 | Dec 12 | | | | |
| run20 | 10.212.0.0/16 | Dec 12 | | | | |
| run21 | 10.213.0.0/16 | Dec 12 | | | | |

## Evidence: "Be A Man" extra credit

| BAM | What | Result | Evidence |
|---|---|---|---|
| 9.1 | Rename without destroying (`moved` block) | Rename alone: 1 to add, 1 to destroy → with `moved`: 0/0/0 → destroyed (1) | `BAM_9.1.jpg`, `bam9/bam9.1_moved/` |
| 9.2 | One NAT per AZ | Code ready, plans 24 to add; build + Resource map with the run batches | `bam9/bam9.2_nat_per_az/` |
| 9.3 | Automate the 21 runs with human gates + run_log.md | Script written | `bam9/bam9.3_run_lab/run_lab.sh` |
| 9.4 | Change control in Jira | Script written; needs Jira API token | `bam9/bam9.4_change_control/tfplan_to_jira.py` |
| 9.5 | Approval gate | Script written; needs Jira API token | `bam9/bam9.5_approval_gate/tf_apply_if_approved.py` |
| 9.6 | Variables with validation | Bad `second_octet` and `vpc_name` rejected; replacement plan read, not applied; 18 destroyed | `BAM_9.6.jpg`, `bam9/bam9.6_variables/` |
| 9.7 | Refactor into a module | 18 moved blocks → 0/0/0; then 18 destroyed | `BAM_9.7.jpg`, `BAM_9.7_destroy.jpg`, `bam9/bam9.7_module/` |

## Files

- `class5_lab/`: the class 5 code as I ran it (files 0–5, `outputs.tf`, `A-backend.tf` with the account number masked, `bootstrap_state/`), plus `run_one_21runs.sh`, the per-run script for the 21 runs.
- No `terraform.tfstate`, `.terraform/`, `.tfvars`, or `*.tfplan` / `*.plan` files are in this repo.
