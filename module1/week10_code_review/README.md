# Week 10: code ready for review

Ronnie Baker · SEIR Foundations Class 8 · Week 10 (assigned Dec 15, due Dec 21, 2026)

Week 10 asks us to finish last week's work, write the code from Aaron's Sunday classes, and bring code to review, "ideally code you wrote from just messing around", with comments on the parts we're unsure about, our questions, and the docs we used.

## Code I'm bringing

| Code | What it is | Where |
|---|---|---|
| count vs. for_each experiment | "Messing around": removing an item from the middle of a list | [`count_vs_for_each/`](count_vs_for_each/) |
| S3 static site (Week 11, done early) | Aaron's lab, built in Terraform, applied and destroyed | [`../lesson4b_s3_static_site/`](../lesson4b_s3_static_site/) |
| BAM_9.6 variables + validation | `vpc_name`, `second_octet` with `validation` blocks | [`../lesson4a_terraform/bam9/bam9.6_variables/`](../lesson4a_terraform/bam9/bam9.6_variables/) |
| BAM_9.7 module + 18 `moved` blocks | Files 1–5 refactored into `modules/network` with 0 changes | [`../lesson4a_terraform/bam9/bam9.7_module/`](../lesson4a_terraform/bam9/bam9.7_module/) |
| BAM_9.3 `run_lab.sh` | IPAD with gates, plan-count checks, a daily limit, and `run_log.md` | [`../lesson4a_terraform/bam9/bam9.3_run_lab/`](../lesson4a_terraform/bam9/bam9.3_run_lab/) |

## Experiment: count vs. for_each ([`count_vs_for_each/`](count_vs_for_each/))

I built three `terraform_data` "subnets" two ways (no cloud provider, so it costs nothing), then planned with the **middle** one removed. Full output: [`experiment_output.txt`](count_vs_for_each/experiment_output.txt).

| | count | for_each |
|---|---|---|
| Address | `subnet_count[0]`, `[1]`, `[2]` (position) | `subnet_each["public-a"]` … (key) |
| Remove `public-b` | `[1]` **updated** (b → c) and `[2]` **destroyed** | only `["public-b"]` **destroyed** |

**Insight:** with `count`, everything after the removed item shifts down one index. With a real `aws_subnet`, changing `cidr_block` forces replacement, so removing subnet B would **destroy and recreate subnet C** and anything in it. `for_each` keys by name, so only B goes. This is the same "an address is an identity" lesson as the 21 runs and BAM_9.1's `moved` block.

## Questions for review

1. In BAM_9.2 I used `count = 3` for the NATs. Should that be `for_each` over the AZ names, given this experiment?
2. The class files use `hashicorp/aws ~> 3.0`, while the S3 lab uses `~> 6.0`. What breaks when upgrading the class network from 3.x to 6.x (for example `aws_eip`'s `vpc = true` → `domain = "vpc"`)?
3. BAM_9.7 needed 18 `moved` blocks. Is there a way to move a whole set of resources into a module with fewer blocks, or is one block per resource normal?
4. TF Cert vs. AWS TF Udemy: [FILL IN: one snippet where the two courses do the same thing differently]
5. [FILL IN: questions from Aaron's Sunday classes]

## Still yours ([FILL IN])

- [ ] Watch the Sunday classes you missed and write Aaron's code the way he does → add the folder here (e.g. `aaron_sundays/`)
- [ ] Udemy TF Cert Sections 3–4 and AWS TF Section 2 (10–16) + 3: write and run the code (Week 9 screenshots)
- [ ] Add your own comments in the code wherever you're unsure

## Docs

- [`count`](https://developer.hashicorp.com/terraform/language/meta-arguments/count), [`for_each`](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each), and the "When to use for_each instead of count" section
- [`terraform_data`](https://developer.hashicorp.com/terraform/language/resources/terraform-data)
- [Refactoring / `moved`](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)

> Drafted with Claude (Claude Code) on 2026-12-19. The experiment ran locally the same day.
