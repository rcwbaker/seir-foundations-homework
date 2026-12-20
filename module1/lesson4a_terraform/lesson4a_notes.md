# Lesson 4A Notes: Terraform (Weeks 8 and 9)

Region for everything: **eu-west-1 (Ireland)**. AWS CLI profile: `seirfoundations`. Terraform **v1.17.3**, AWS provider **hashicorp/aws v3.76.1** (the class files pin `~> 3.0`). Times are Central (CST).

## What Terraform did (class lab, files 0 and 1)

I ran `terraform init` in a `class5` folder that held only `0-Auth.tf` and `1-VPC.tf`. Init downloaded the AWS provider (v3.76.1, because `0-Auth.tf` pins `~> 3.0`) into `.terraform/` and wrote the lock file. `terraform plan` compared my code with what was in state (nothing yet) and said **1 to add, 0 to change, 0 to destroy**. The one resource was `aws_vpc.app1`, a VPC with CIDR `10.32.0.0/16` and the tags Name=app1, Owner=Chewbacca, Planet=Mustafar, Service=application1. I saved the plan with `-out=vpc.tfplan`, read it, then applied exactly that plan, and AWS created `vpc-05b1409364718ed92` in about 6 seconds. At that point the state lived in a local `terraform.tfstate` file next to the code: it is the map from the address `aws_vpc.app1` to the real VPC ID, and Terraform reads it on every plan to know what already exists. `terraform state list` showed only `aws_vpc.app1`, and `terraform state show aws_vpc.app1` showed the same VPC ID and CIDR as the console screenshot. What went wrong: my first try at a screenshot window was too small to fit the output, and the AWS console hid the menu-bar clock while Chrome was full screen, so I had to take the console shot in a normal window.

## Remote state and the network (class 5 lab)

The class 5 lab moved the state off my laptop and then built the rest of the network. A backend can't create the bucket it stores state in, so a separate small Terraform project (`bootstrap_state/`) with its own local state created the S3 bucket first: bucket, versioning, public access block, encryption and a `class5/` folder marker, **5 added**. I pointed `A-backend.tf` at that bucket with key `class5/terraform.tfstate` and S3-native locking (`use_lockfile = true`), then ran `terraform init -migrate-state` and answered yes to copy my existing state into S3. `aws s3api head-object` on `class5/terraform.tfstate` returned exit code **0**, the state list still showed only `aws_vpc.app1`, and `plan -detailed-exitcode` returned **0** (no changes), so the migration did not try to rebuild anything. Then files 2–5 (six subnets, the Internet Gateway, one Elastic IP, one NAT gateway, two route tables and six associations) planned as **17 to add**, which I saved as text (`network-plan-1796815062.txt`) and applied: **17 added, 18 in state**. Finally a reviewed destroy removed all **18**; the NAT gateway showed `deleted`, no Elastic IPs were left, and the S3 bucket stayed (it has its own state, so the class destroy can't touch it).

**The single NAT gateway question.** The class design has one NAT gateway, in `public-eu-west-1a`, and all three private subnets route through it. That is cheaper (one NAT is about $0.048 per hour in Ireland, roughly $35 a month, plus $0.048 per GB processed), but it is a single point of failure: if eu-west-1a has a problem, the private subnets in 1b and 1c lose their way out to the internet too. It also means traffic from 1b and 1c crosses AZs to reach the NAT, which AWS charges for. Production designs usually put one NAT in each AZ (BAM_9.2) and give each AZ's private subnets their own route table; for a lab that is torn down after every run, one NAT is the sensible trade-off.

## 21 runs

The 21 runs use a separate `class5_21runs` folder with only files 0–5 (no backend, no outputs) and its own local state. Each run copies a clean template, replaces `app1` with `runNN` and `10.32.` with `10.(192+NN).`, so run01 is `10.193.0.0/16` (my Week 7 CIDR) and run21 is `10.213.0.0/16`. Every plan is saved with a timestamped name and as text, and must say **18 to add, 0 to change, 0 to destroy**; every destroy is a reviewed destroy plan that must say **18 to destroy**, followed by an empty state list. The submitted runs are done in three batches of 7 on separate days, per the max-7-per-day rule; the evidence table in the README has a row per run. Doing the same change 21 times showed me why the plan check matters: the only thing that changes is the name and the CIDR, so any other difference in the plan would mean the template or the find-and-replace went wrong.

## Mistakes I made

- My first screenshot window was too small, so the plan scrolled off before I captured it. I switched to capturing the destroy and the state show in separate windows.
- For BAM_8.1 I first destroyed by applying a saved destroy plan, which prints "Apply complete! … 1 destroyed" instead of "Destroy complete!". I rebuilt and used `terraform destroy` so the screenshot shows the expected line.
- A `sed` find-and-replace for BAM_9.7 also renamed the resource label `aws_vpc.app1`, so every other file pointed at a resource that no longer existed. `terraform plan` caught it before anything was created; I fixed the label and re-planned.
- The console hides the menu-bar clock in full screen, and my menu-bar clock didn't show the date until I turned on "Show date".

## Commands I now know by heart

```bash
whoami && date
terraform init
terraform fmt
terraform validate
terraform plan -out=network.tfplan
terraform show -no-color network.tfplan > network-plan-$(date +%s).txt
terraform apply network.tfplan
terraform state list
terraform state show aws_vpc.app1
terraform output
terraform init -migrate-state
aws s3api head-object --bucket <bucket> --key class5/terraform.tfstate
terraform plan -detailed-exitcode        # 0 = no changes, 2 = changes
pwd && terraform destroy                 # always pwd first
```

## BAM

Time proof: every terminal screenshot runs `whoami && date`; console screenshots include the menu-bar clock with the date. Account numbers are masked as `XXXXXXXXXXXX`.

### BAM_8.1: my own VPC, built, checked, destroyed

- Folder `bam8_mine` next to `class5`, its own `0-Auth.tf` and `1-VPC.tf`, resource `aws_vpc.mine`.
- VPC `vpc-0fc2e23b7a3c09013`, CIDR **10.193.0.0/16** (my Week 7 CIDR).
- `state show` showed the CIDR and **Owner = Chewbacca**. The Owner tag came from copying the class `1-VPC.tf`, which tags everything Owner = Chewbacca; I only changed the label, Name and CIDR.
- `pwd` before destroy showed `.../lesson4a/bam8_mine`, and the destroy plan named only `aws_vpc.mine`. **Destroy complete! Resources: 1 destroyed.**, then an empty state list.
- Why a separate folder keeps the class VPC safe: Terraform only manages what is in the state of the folder you run it in. `bam8_mine` has its own state with only `aws_vpc.mine`, so even a full `terraform destroy` there can't reach `aws_vpc.app1`, which lives in the class5 state.

### BAM_9.1: rename without destroying (`bam9/bam9.1_moved`)

Renaming `aws_vpc.mine` to `aws_vpc.mine_renamed` alone planned **1 to add, 1 to destroy** (Terraform sees a new address, so it would replace the VPC). Adding a `moved { from = aws_vpc.mine, to = aws_vpc.mine_renamed }` block changed the plan to **0 to add, 0 to change, 0 to destroy** ("has moved to"). Then destroyed: 1 destroyed, empty state.

### BAM_9.2: one NAT per AZ (`bam9/bam9.2_nat_per_az`)

Built Dec 10 at 00:46 CST: **24 added** (VPC, 6 subnets, IGW, 3 EIPs, 3 NATs, 1 public route table, 3 private route tables, 6 associations), using `count` for the EIPs, NATs, private route tables and associations. The Resource map shows nat-eu-west-1a, 1b and 1c, each private subnet routing through the NAT in its own AZ. Then **24 destroyed** and an empty state list.
- Ireland NAT price: about **$0.048 per NAT-hour** plus **$0.048 per GB** processed.
- 1 NAT ≈ 730 h × $0.048 ≈ **$35/month**; 3 NATs ≈ **$105/month**, before data charges.
- Regional NAT Gateway: AWS's newer regional availability mode lets one NAT gateway resource cover the AZs of a VPC instead of one zonal NAT per AZ (check the current NAT gateway docs for pricing and limits before using it).

### BAM_9.3: automate the 21 runs (`bam9/bam9.3_run_lab/run_lab.sh`)

Script written: it does the find-and-replace, saves the plan text, and stops at a human gate before apply (type the run name, e.g. `run08`), after the screenshot, and before the reviewed destroy (type `yes`). It refuses plans that aren't exactly 18 to add / 18 to destroy, prints `pwd` before every destroy, appends a row to `run_log.md` (my added feature), prints that row, and ends with `Run NN complete`. It blocks an 8th run on the same calendar day.

**Why not `-auto-approve`?** It would make all 21 runs fast and unattended, but then nobody reads the plan before it runs. One thing that could go wrong: the find-and-replace misses a file (or the template changes), so a plan quietly says something other than 18 to add, for example replacing or destroying a resource. With `-auto-approve` that change is applied before anyone sees it, and the NAT gateways bill by the hour if a destroy then fails unattended. Making me type the run name before apply also stops a stray `yes` (from muscle memory or a pipe) from applying the wrong run.

### BAM_9.4 and 9.5: change control and approval gate in Jira

Scripts written: `tfplan_to_jira.py` (Create issue + Add attachment, saves `change_control/network-plan-<timestamp>.txt`) and `tf_apply_if_approved.py` (applies only if the ticket is Approved and the attached plan matches byte for byte, comments on the ticket either way). They need a Jira API token in environment variables, so they haven't been run yet.

### BAM_9.6: variables with validation (`bam9/bam9.6_variables`)

`vpc_name` (lowercase letters/digits/hyphens, 3–21 characters) and `second_octet` (whole number 100–199, the 10.1YY rule). Built with the defaults (18 added), then `-var second_octet=300` and `-var vpc_name="Bad_Name!"` were both rejected by the validation rules before any plan. `-var second_octet=161` planned a replacement (VPC and subnets must be replaced: 16 to add, 1 to change, 16 to destroy), which I read and did not apply. Then **18 destroyed**.

### BAM_9.7: refactor into a module (`bam9/bam9.7_module`)

Built flat (18), moved files 1–5 into `modules/network`, and called it from `main.tf`. Without moved blocks the plan was **18 to add, 18 to destroy**. I generated **18 moved blocks** from `terraform state list` (`aws_x.y` → `module.network.aws_x.y`), and the plan became **0 to add, 0 to change, 0 to destroy** with all 18 "has moved to module.network". Then **18 destroyed**.
