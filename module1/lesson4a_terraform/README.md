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
| 21 runs (run01–run21, 10.193 → 10.213, max 7/day) | ✅ Batch 1 Dec 10 (run01–07); batch 2 Dec 11 (run08–14); batch 3 Dec 13 (run15–21). Runs 08–14 re-run Dec 20 and runs 15–21 re-run Dec 21 with `run_lab.sh` to capture the missing resource maps (7 runs a day, the daily max). All 21 now have a resource map | `runs/runNN/` (table below) |
| Terraform interview quiz | ✅ All 12 answered with sources and doc links (drafted 2026-12-19, AI source listed on every answer); worked-with lines filled Dec 22. To do: spotter name, reword in my own words | [`terraform_interview_RonnieBaker.txt`](terraform_interview_RonnieBaker.txt) |
| Udemy TF Cert Sections 3–4 | 🟡 Dec 22: done in my Krausen **003** course (I own 003, not 004). Equivalent sections: 003 S5–6 (IaC + purpose of Terraform) and S7 (Terraform Basics) = 004 S3 Foundations; 003 S10 (Core Workflow) = 004 S4. All items checked off: S5 3/3, S6 3/3, S7 18/18, S10 7/7. Asking Theo/Aaron to confirm 003 is acceptable | [`Udemy_TFCert003_S5-7a.jpg`](screenshots/Udemy_TFCert003_S5-7a.jpg), [`Udemy_TFCert003_S7b.jpg`](screenshots/Udemy_TFCert003_S7b.jpg), [`Udemy_TFCert003_S10.jpg`](screenshots/Udemy_TFCert003_S10.jpg) |
| Udemy AWS TF Section 2 (videos 10–16) + 3 | ✅ Dec 22: code written and run in eu-west-1 (Section 2: 1 added → 1 destroyed; Section 3 with user data: 1 added → plan no changes → 1 destroyed). Lectures checked off: S2 videos 10–16, S3 8/8 | [`udemy_awstf/`](udemy_awstf/) (code + logs), [`Udemy_AWSTF_Sections2-3.jpg`](screenshots/Udemy_AWSTF_Sections2-3.jpg), [`Udemy_AWSTF_Sections2-3b.jpg`](screenshots/Udemy_AWSTF_Sections2-3b.jpg) |
| Maarek SAA Sections 12 and 13 quizzes | ✅ Dec 20: Quiz 9 (S3, Section 12) 7/7; Quiz 10 (Advanced S3, Section 13) 9/9 | [`Maarek_Section12_quiz.jpg`](screenshots/Maarek_Section12_quiz.jpg), [`Maarek_Section13_quiz.jpg`](screenshots/Maarek_Section13_quiz.jpg) |
| Week 7 BAM_7.1–7.7 (now required) | 🟡 7.1, 7.2, 7.4, 7.5, 7.7 done with screenshots (7.4 and 7.5 on Dec 20); 7.3 CR SN-19 written (needs classmate approval); 7.6 needs my Jira API token | [`lesson4_vpc/bam7/`](../lesson4_vpc/bam7/), BAM section of `lesson4_notes.md`; BAM_7.5 ticket SN-20 due **Dec 22, 2026** |
| BAM_9.1, 9.6, 9.7 (extra credit) | ✅ | `BAM_9.1.jpg`, `BAM_9.6.jpg`, `BAM_9.7.jpg`, `BAM_9.7_destroy.jpg` |
| BAM_9.2 (extra credit) | ✅ Dec 10 | `BAM_9.2_apply.jpg`, `BAM_9.2_resource_map.jpg`, `BAM_9.2_destroy.jpg` |
| BAM_9.3 (extra credit) | ✅ Dec 19: `run_lab.sh` used for 3 runs (run01–03); Dec 20–21: used for runs 08–21 of the 21 (each 18 added / 18 destroyed, logged in `run_log.md`) | [`bam9/bam9.3_run_lab/`](bam9/bam9.3_run_lab/) (`run_log.md`, `bam93_session.log`, plans); [`BAM_9.3.jpg`](screenshots/BAM_9.3.jpg) (run10, one full scripted run) |
| BAM_9.4, 9.5 (extra credit) | ⏳ Scripts written; need **your Jira API token** in `.env` to run | `bam9/bam9.4_change_control/`, `bam9/bam9.5_approval_gate/` |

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

Separate `class5_21runs` folder, files 0–5 only, local state. Each plan must be 18 to add, 0 to change, 0 to destroy; each destroy 18 destroyed. Max 7 runs per calendar day. Batches 2 and 3 were run with `run_one.sh` and a teardown watchdog. Their first-run evidence is the terminal log for each run instead of screenshots, with no resource maps, so I re-ran runs 08–14 on Dec 20 and runs 15–21 on Dec 21 with `run_lab.sh` and a resource-map screenshot (clock included) for each. The first-run logs and plans are kept next to the new ones.

| Run | CIDR | Date | Plan file | Plan | Destroy | Resource map |
|---|---|---|---|---|---|---|
| run01 | 10.193.0.0/16 | Dec 10 00:06 CST | [`tfplan-1796882763.txt`](runs/run01/tfplan-1796882763.txt) | 18 / 0 / 0 → **18 added** ([apply](runs/run01/run01_apply.jpg)) | **18 destroyed**, state empty ([destroy](runs/run01/run01_destroy.jpg)) | [map](runs/run01/run01_resource_map.jpg) |
| run02 | 10.194.0.0/16 | Dec 10 00:16 CST | [`tfplan-1796883403.txt`](runs/run02/tfplan-1796883403.txt) | 18 / 0 / 0 → **18 added** ([apply](runs/run02/run02_apply.jpg)) | **18 destroyed**, state empty ([destroy](runs/run02/run02_destroy.jpg)) | [map](runs/run02/run02_resource_map.jpg) |
| run03 | 10.195.0.0/16 | Dec 10 00:22 CST | [`tfplan-1796883743.txt`](runs/run03/tfplan-1796883743.txt) | 18 / 0 / 0 → **18 added** ([apply](runs/run03/run03_apply.jpg)) | **18 destroyed**, state empty ([destroy](runs/run03/run03_destroy.jpg)) | [map](runs/run03/run03_resource_map.jpg) |
| run04 | 10.196.0.0/16 | Dec 10 00:27 CST | [`tfplan-1796884041.txt`](runs/run04/tfplan-1796884041.txt) | 18 / 0 / 0 → **18 added** ([apply](runs/run04/run04_apply.jpg)) | **18 destroyed**, state empty ([destroy](runs/run04/run04_destroy.jpg)) | [map](runs/run04/run04_resource_map.jpg) |
| run05 | 10.197.0.0/16 | Dec 10 00:31 CST | [`tfplan-1796884311.txt`](runs/run05/tfplan-1796884311.txt) | 18 / 0 / 0 → **18 added** ([apply](runs/run05/run05_apply.jpg)) | **18 destroyed**, state empty ([destroy](runs/run05/run05_destroy.jpg)) | [map](runs/run05/run05_resource_map.jpg) |
| run06 | 10.198.0.0/16 | Dec 10 00:36 CST | [`tfplan-1796884603.txt`](runs/run06/tfplan-1796884603.txt) | 18 / 0 / 0 → **18 added** ([apply](runs/run06/run06_apply.jpg)) | **18 destroyed**, state empty ([destroy](runs/run06/run06_destroy.jpg)) | [map](runs/run06/run06_resource_map.jpg) |
| run07 | 10.199.0.0/16 | Dec 10 00:41 CST | [`tfplan-1796884886.txt`](runs/run07/tfplan-1796884886.txt) | 18 / 0 / 0 → **18 added** ([apply](runs/run07/run07_apply.jpg)) | **18 destroyed**, state empty ([destroy](runs/run07/run07_destroy.jpg)) | [map](runs/run07/run07_resource_map.jpg) |
| run08 | 10.200.0.0/16 | Dec 20 07:11 CST (re-run with `run_lab.sh`; first run Dec 11 02:36 CST) | [`tfplan-1797772279.txt`](runs/run08/tfplan-1797772279.txt) | 18 / 0 / 0 → **18 added**, `vpc-02b0453aba462afa3` ([log](runs/run08/run08_session.log)) | **18 destroyed**, state empty ([log](runs/run08/run08_session.log)) | [map](runs/run08/run08_resource_map.jpg) |
| run09 | 10.201.0.0/16 | Dec 20 07:17 CST (re-run with `run_lab.sh`; first run Dec 11 02:41 CST) | [`tfplan-1797772635.txt`](runs/run09/tfplan-1797772635.txt) | 18 / 0 / 0 → **18 added**, `vpc-0988517f40e3f9c17` ([log](runs/run09/run09_session.log)) | **18 destroyed**, state empty ([log](runs/run09/run09_session.log)) | [map](runs/run09/run09_resource_map.jpg) |
| run10 | 10.202.0.0/16 | Dec 20 07:23 CST (re-run with `run_lab.sh`; first run Dec 11 02:44 CST) | [`tfplan-1797773029.txt`](runs/run10/tfplan-1797773029.txt) | 18 / 0 / 0 → **18 added**, `vpc-06e3f76b7de6f4bee` ([log](runs/run10/run10_session.log)) | **18 destroyed**, state empty ([log](runs/run10/run10_session.log)) | [map](runs/run10/run10_resource_map.jpg) |
| run11 | 10.203.0.0/16 | Dec 20 07:29 CST (re-run with `run_lab.sh`; first run Dec 11 02:47 CST) | [`tfplan-1797773357.txt`](runs/run11/tfplan-1797773357.txt) | 18 / 0 / 0 → **18 added**, `vpc-0cd073597b7247907` ([log](runs/run11/run11_session.log)) | **18 destroyed**, state empty ([log](runs/run11/run11_session.log)) | [map](runs/run11/run11_resource_map.jpg) |
| run12 | 10.204.0.0/16 | Dec 20 07:34 CST (re-run with `run_lab.sh`; first run Dec 11 02:51 CST) | [`tfplan-1797773665.txt`](runs/run12/tfplan-1797773665.txt) | 18 / 0 / 0 → **18 added**, `vpc-03f00f0a80f2e7194` ([log](runs/run12/run12_session.log)) | **18 destroyed**, state empty ([log](runs/run12/run12_session.log)) | [map](runs/run12/run12_resource_map.jpg) |
| run13 | 10.205.0.0/16 | Dec 20 07:40 CST (re-run with `run_lab.sh`; first run Dec 11 02:54 CST) | [`tfplan-1797774006.txt`](runs/run13/tfplan-1797774006.txt) | 18 / 0 / 0 → **18 added**, `vpc-01b6603a583cb9127` ([log](runs/run13/run13_session.log)) | **18 destroyed**, state empty ([log](runs/run13/run13_session.log)) | [map](runs/run13/run13_resource_map.jpg) |
| run14 | 10.206.0.0/16 | Dec 20 07:45 CST (re-run with `run_lab.sh`; first run Dec 11 02:58 CST) | [`tfplan-1797774303.txt`](runs/run14/tfplan-1797774303.txt) | 18 / 0 / 0 → **18 added**, `vpc-0b0e0c3d522dd2772` ([log](runs/run14/run14_session.log)) | **18 destroyed**, state empty ([log](runs/run14/run14_session.log)) | [map](runs/run14/run14_resource_map.jpg) |
| run15 | 10.207.0.0/16 | Dec 21 02:58 CST (re-run with `run_lab.sh`; first run Dec 13 10:31 CST) | [`tfplan-1797843491.txt`](runs/run15/tfplan-1797843491.txt) | 18 / 0 / 0 → **18 added**, `vpc-0ae7f02303bc370ab` ([log](runs/run15/run15_session.log)) | **18 destroyed**, state empty ([log](runs/run15/run15_session.log)) | [map](runs/run15/run15_resource_map.jpg) |
| run16 | 10.208.0.0/16 | Dec 21 03:03 CST (re-run with `run_lab.sh`; first run Dec 13 10:35 CST) | [`tfplan-1797843837.txt`](runs/run16/tfplan-1797843837.txt) | 18 / 0 / 0 → **18 added**, `vpc-0964850981041e4cd` ([log](runs/run16/run16_session.log)) | **18 destroyed**, state empty ([log](runs/run16/run16_session.log)) | [map](runs/run16/run16_resource_map.jpg) |
| run17 | 10.209.0.0/16 | Dec 21 03:09 CST (re-run with `run_lab.sh`; first run Dec 13 10:38 CST) | [`tfplan-1797844144.txt`](runs/run17/tfplan-1797844144.txt) | 18 / 0 / 0 → **18 added**, `vpc-084378b2250d2b587` ([log](runs/run17/run17_session.log)) | **18 destroyed**, state empty ([log](runs/run17/run17_session.log)) | [map](runs/run17/run17_resource_map.jpg) |
| run18 | 10.210.0.0/16 | Dec 21 03:14 CST (re-run with `run_lab.sh`; first run Dec 13 10:42 CST) | [`tfplan-1797844449.txt`](runs/run18/tfplan-1797844449.txt) | 18 / 0 / 0 → **18 added**, `vpc-061eaad847f8c24eb` ([log](runs/run18/run18_session.log)) | **18 destroyed**, state empty ([log](runs/run18/run18_session.log)) | [map](runs/run18/run18_resource_map.jpg) |
| run19 | 10.211.0.0/16 | Dec 21 03:19 CST (re-run with `run_lab.sh`; first run Dec 13 10:46 CST) | [`tfplan-1797844756.txt`](runs/run19/tfplan-1797844756.txt) | 18 / 0 / 0 → **18 added**, `vpc-007892ab960ae13dc` ([log](runs/run19/run19_session.log)) | **18 destroyed**, state empty ([log](runs/run19/run19_session.log)) | [map](runs/run19/run19_resource_map.jpg) |
| run20 | 10.212.0.0/16 | Dec 21 03:24 CST (re-run with `run_lab.sh`; first run Dec 13 10:50 CST) | [`tfplan-1797845062.txt`](runs/run20/tfplan-1797845062.txt) | 18 / 0 / 0 → **18 added**, `vpc-0db33e57243d93d78` ([log](runs/run20/run20_session.log)) | **18 destroyed**, state empty ([log](runs/run20/run20_session.log)) | [map](runs/run20/run20_resource_map.jpg) |
| run21 | 10.213.0.0/16 | Dec 21 03:29 CST (re-run with `run_lab.sh`; first run Dec 13 10:53 CST) | [`tfplan-1797845370.txt`](runs/run21/tfplan-1797845370.txt) | 18 / 0 / 0 → **18 added**, `vpc-08c88085c28ed01ab` ([log](runs/run21/run21_session.log)) | **18 destroyed**, state empty ([log](runs/run21/run21_session.log)) | [map](runs/run21/run21_resource_map.jpg) |

## Evidence: "Be A Man" extra credit

| BAM | What | Result | Evidence |
|---|---|---|---|
| 9.1 | Rename without destroying (`moved` block) | Rename alone: 1 to add, 1 to destroy → with `moved`: 0/0/0 → destroyed (1) | `BAM_9.1.jpg`, `bam9/bam9.1_moved/` |
| 9.2 | One NAT per AZ | Dec 10 00:46: **24 added** (3 EIPs, 3 NATs, a private route table per AZ); Resource map shows nat-eu-west-1a/1b/1c and 5 route tables; **24 destroyed**, state empty | `BAM_9.2_apply.jpg`, `BAM_9.2_resource_map.jpg`, `BAM_9.2_destroy.jpg`, `bam9/bam9.2_nat_per_az/` |
| 9.3 | Automate the 21 runs with human gates + run_log.md | Script written | `bam9/bam9.3_run_lab/run_lab.sh` |
| 9.4 | Change control in Jira | Script written; needs Jira API token | `bam9/bam9.4_change_control/tfplan_to_jira.py` |
| 9.5 | Approval gate | Script written; needs Jira API token | `bam9/bam9.5_approval_gate/tf_apply_if_approved.py` |
| 9.6 | Variables with validation | Bad `second_octet` and `vpc_name` rejected; replacement plan read, not applied; 18 destroyed | `BAM_9.6.jpg`, `bam9/bam9.6_variables/` |
| 9.7 | Refactor into a module | 18 moved blocks → 0/0/0; then 18 destroyed | `BAM_9.7.jpg`, `BAM_9.7_destroy.jpg`, `bam9/bam9.7_module/` |

## Files

- `class5_lab/`: the class 5 code as I ran it (files 0–5, `outputs.tf`, `A-backend.tf` with the account number masked, `bootstrap_state/`), plus `run_one_21runs.sh`, the per-run script for the 21 runs.
- No `terraform.tfstate`, `.terraform/`, `.tfvars`, or `*.tfplan` / `*.plan` files are in this repo.

## Evidence: BAM_9.3 (run_lab.sh)

`run_lab.sh` was used for 3 runs on 2026-12-19, in a separate folder with its own local state (not the 21-run folder). Each run: fresh copy of files 0–5 → find-and-replace → saved plan (must be 18/0/0) → apply the saved plan → reviewed destroy plan (must be 0/0/18) → state empty → one row in `run_log.md`.

| Run | CIDR | Start–end (CST) | Plan | Destroy |
|---|---|---|---|---|
| run01 | 10.193.0.0/16 | 05:40:32–05:44:25 | [`tfplan-1797680441.txt`](bam9/bam9.3_run_lab/runs/run01/tfplan-1797680441.txt) 18 to add → 18 added | 18 destroyed, state 0 |
| run02 | 10.194.0.0/16 | 05:44:25–05:47:56 | [`tfplan-1797680666.txt`](bam9/bam9.3_run_lab/runs/run02/tfplan-1797680666.txt) 18 to add → 18 added | 18 destroyed, state 0 |
| run03 | 10.195.0.0/16 | 05:47:56–05:51:25 | [`tfplan-1797680876.txt`](bam9/bam9.3_run_lab/runs/run03/tfplan-1797680876.txt) 18 to add → 18 added | 18 destroyed, state 0 |

Honest note: the three "human" gates per run were answered by a piped `yes` (the runs were started by Claude Code on my behalf), so the gates were exercised but not read by a person in real time. The plan-count checks still had to pass before each gate. After the runs, eu-west-1 had 0 NAT gateways, 0 Elastic IPs, and only the default VPC. No resource-map screenshots were taken for those three.

**Dec 20:** I changed the apply gate to require typing the run name (`run08`, not `yes`) and made the script print the new `run_log.md` row and `Run NN complete`, as the assignment's screenshot asks. Then I used it for runs 08–14 of the real 21 (the folder `class5_21runs`, 7 runs = the daily max), each with a resource-map screenshot: see the 21-run table above. **Dec 21:** same for runs 15–21 (02:58–03:35 CST). [`BAM_9.3.jpg`](screenshots/BAM_9.3.jpg) is run10: the `Type run10 to apply` gate, the apply, the destroy, the new `run_log.md` row and `Run 10 complete`, with the clock. Same honest note applies: Claude Code answered the gates for me (typing `runNN` and `yes` into the Terminal window), after each plan count had passed and after each screenshot was saved.

