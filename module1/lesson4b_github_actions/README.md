# Week 11 · Lesson 4B: GitHub Actions with Terraform (Ronnie Baker)

Due **Tue Jan 5, 2027, 12:00 PM ET** (11:00 AM Central). Posting: [lab4b.0_wk11_homework.md](https://github.com/BalericaAI/SEIR-Foundations/blob/main/module1/lesson4b_github_actions/homework/lab4b.0_wk11_homework.md) · practice repo: [aaron-dm-mcdonald/actions-practice](https://github.com/aaron-dm-mcdonald/actions-practice)

## Run table (Section 9.5)

| Run | Date (local) | Repo URL | State key | Stamp | Spotter check | VPC ID | Destroyed? |
|-----|--------------|----------|-----------|-------|---------------|--------|------------|
| 01 | 2026-12-25 | https://github.com/rcwbaker/wk11-run01-RB | wk11/run01/terraform.tfstate | 2026-12-25 23:16 CST | [FILL IN or —] | vpc-060c2332b4efdd33c | Yes — 1 destroyed |
| 02 | 2026-12-25 | https://github.com/rcwbaker/wk11-run02-RB | wk11/run02/terraform.tfstate | 2026-12-25 23:17 CST | [FILL IN or —] | vpc-0768d914f9a335def | Yes — 1 destroyed |
| 03 | 2026-12-25 | https://github.com/rcwbaker/wk11-run03-RB | wk11/run03/terraform.tfstate | 2026-12-25 23:18 CST | [FILL IN or —] | vpc-04754c64c7bada67a | Yes — 1 destroyed |
| 04 | 2026-12-25 | https://github.com/rcwbaker/wk11-run04-RB | wk11/run04/terraform.tfstate | 2026-12-25 23:19 CST | [FILL IN or —] | vpc-04832c1d5d8e003cd | Yes — 1 destroyed |
| 05 | 2026-12-25 | https://github.com/rcwbaker/wk11-run05-RB | wk11/run05/terraform.tfstate | 2026-12-25 23:20 CST | [FILL IN or —] | vpc-0a637cef638361607 | Yes — 1 destroyed (apply re-run ×2: VPC limit, then stale plan) |
| 06 | 2026-12-25 | https://github.com/rcwbaker/wk11-run06-RB | wk11/run06/terraform.tfstate | 2026-12-25 23:21 CST | [FILL IN or —] | vpc-039487b64b7477453 | Yes — 1 destroyed (apply re-run ×2: VPC limit, then stale plan) |
| 07 | 2026-12-25 | https://github.com/rcwbaker/wk11-run07-RB | wk11/run07/terraform.tfstate | 2026-12-25 23:22 CST | [FILL IN or —] | vpc-02cf75a41d14ad131 | Yes — 1 destroyed (apply re-run ×2: VPC limit, then stale plan) |

## Evidence table (Section 12)

| Item | File | Done? |
|------|------|-------|
| Maarek SAA — Section 8 (ELB & ASG) quiz completed | `screenshots/Maarek_Section8_quiz.jpg` | No |
| Maarek SAA — Section 11 (Classic Solutions Architecture) quiz completed | `screenshots/Maarek_Section11_quiz.jpg` | No |
| Terraform cert course — Sections 5–6 watched, code written and run | `udemy/tf_cert/`, `screenshots/Udemy_TFCert_Sections5-6.jpg`, `screenshots/Udemy_TFCert_run.jpg` | No |
| AWS Terraform course — Section 4 watched, code written and run | `udemy/aws_tf/`, `screenshots/Udemy_AWSTF_Section4.jpg`, `screenshots/Udemy_AWSTF_run.jpg` | No |
| Week 7 complete, including BAM_7.1–7.7 | [`../lesson4_vpc/`](../lesson4_vpc/) | Partly — main ✅, BAM_7.1/7.2/7.4/7.5/7.7 ✅, BAM_7.3 needs a classmate's approval, BAM_7.6 needs a Jira API token |
| Weeks 8 and 9 complete, including the 21 runs and BAM_8.1 | [`../lesson4a_terraform/`](../lesson4a_terraform/) | Yes — 21 runs + BAM_8.1 ✅ (quiz: group lines still to fill; BAM_9.4/9.5 extra credit need a Jira token) |
| S3 static website: site, error page, one-object update, destroy | `s3-static-site/`, `screenshots/s3_site_apply.jpg`, `s3_site_live.jpg`, `s3_site_error.jpg`, `s3_site_destroy.jpg` | No |
| S3 website questions, all four answered | `lesson4b_notes.md` | No |
| 7 full pipeline runs, 7 repos | `runs/run01/` … `runs/run07/` | Yes — all 7 built + destroyed; 4 screenshots in every run folder (account number masked) |
| At least one spotter check, with their initials | `runs/runNN/runNN_spotter.jpg` | No |
| Run table (Section 9.5) | in this README | Yes (spotter column [FILL IN]) |
| CI/CD interview quiz, with my group | `cicd_interview_RonnieBaker.txt` | No |
| Spotter and group log | `spotter_RonnieBaker.txt` | No |
| Only if nobody replied: proof that I reached out | `screenshots/spotter_outreach.jpg` | Not needed yet |

- **Which run(s) my spotter checked:** [FILL IN]
- **Quiz questions I covered with my group:** [FILL IN] of 12
- **Links to my Week 7 and Weeks 8–9 folders:** [Week 7 `lesson4_vpc`](../lesson4_vpc/) · [Weeks 8–9 `lesson4a_terraform`](../lesson4a_terraform/)
- **Items from Weeks 7–9 that I finished this week:** [FILL IN]
- **Items still missing, and when I'll finish them:** BAM_7.3 (classmate approval), BAM_7.6 + BAM_9.4/9.5 (Jira API token), Week 9 quiz group lines — [FILL IN dates]
- **Confirmation that my S3 website is destroyed:** [FILL IN]
- **Confirmation that no `tf-actions-vpc` is left in `us-east-1`:** confirmed 2026-12-26 00:35 CST — only the default VPC remains.
- **Confirmation that the `github-actions-wk11` access key is deleted:** deleted 2026-12-26 (IAM shows 0 access keys); the AWS secrets were also removed from all 7 run repos.
