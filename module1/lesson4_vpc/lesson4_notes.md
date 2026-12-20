# Lesson 4 Notes — VPC

## How I put each EC2 in a different public subnet

I built `ronnie-vpc` (10.193.0.0/16) in us-east-1 with all nine subnets from my design. The three public subnets were `ronnie-public-a` 10.193.1.0/24 in us-east-1a, `ronnie-public-b` 10.193.2.0/24 in us-east-1b, and `ronnie-public-c` 10.193.3.0/24 in us-east-1c. The six private subnets were 10.193.11-13.0/24 (app tier) and 10.193.21-23.0/24 (data tier), one per AZ, on a private route table with no internet route. I built it with the AWS CLI. The subnet is what places an instance: `run-instances --subnet-id`, which is the same choice as **Network settings → Edit → VPC, then Subnet** in the console launch wizard. For instance A I picked `ronnie-vpc` and `ronnie-public-a`, for B `ronnie-public-b`, and for C `ronnie-public-c`, so each landed in a different subnet and AZ. The AZ follows from the subnet, because a subnet lives in exactly one AZ. That's why I never pick the AZ separately.

To get a public IPv4 address I set auto-assign public IP on each launch (`--associate-public-ip-address`, the console's **Auto-assign public IP = Enable**), and also turned on "auto-assign public IPv4" on the three public subnets. Before the port 80 page could load I needed four things. First, an Internet Gateway attached to the VPC. Second, a public route table with `0.0.0.0/0 → igw` associated with all three public subnets. Third, **DNS hostnames** enabled on the VPC, so the instances got a Public IPv4 DNS name. Fourth, a security group *in my VPC* (`ronnie-web-sg`) allowing HTTP 80 from my IP only. The default VPC's security groups don't show up for a different VPC, so I had to create a new one.

What went wrong: Chrome's "always use secure connections" setting rewrote `http://` to `https://`. Port 443 was blocked by my security group, so the request just hung until it timed out instead of falling back to http. I fixed it by allowing 443 from my IP too. Nothing listens on 443, so Chrome gets an immediate refusal and drops back to the http page. Typing `http://` explicitly and adding a site exception also works. The private IPs confirmed each placement: A got 10.193.1.195, B got 10.193.2.198, and C got 10.193.3.219, each inside its matching /24.

## Build summary (2026-12-01)

| Resource | ID / value |
|---|---|
| VPC | `vpc-042623eee14e52b2a`: 10.193.0.0/16, DNS hostnames on |
| Internet Gateway | `igw-05351929b16705d86` |
| Public route table | `rtb-0ab0f6ebe2a9d939f`: 0.0.0.0/0 → IGW, associated with the 3 public subnets |
| Private route table | `rtb-011be3477afb35f49`: local route only, associated with the 6 private subnets |
| Security group | `sg-0e89bd2d92577fa96`: 80 (and 443, see above) from my IP /32 |
| AMI / type | Amazon Linux 2023 (latest SSM alias), t3.micro, IMDSv2 required, User data = `seir_ec2_userdata.sh` |

| Subnet | CIDR | AZ | Subnet ID | Tier |
|---|---|---|---|---|
| ronnie-public-a | 10.193.1.0/24 | us-east-1a | subnet-0a293dd187451db7d | Public |
| ronnie-public-b | 10.193.2.0/24 | us-east-1b | subnet-0b4faf6f1ad056b79 | Public |
| ronnie-public-c | 10.193.3.0/24 | us-east-1c | subnet-05be1d9411ff2c642 | Public |
| ronnie-private1-a | 10.193.11.0/24 | us-east-1a | subnet-06cd3d0403738fd07 | Private 1 (app) |
| ronnie-private1-b | 10.193.12.0/24 | us-east-1b | subnet-04c1cd95ef6e34b61 | Private 1 (app) |
| ronnie-private1-c | 10.193.13.0/24 | us-east-1c | subnet-0d19b7b0210549d2b | Private 1 (app) |
| ronnie-private2-a | 10.193.21.0/24 | us-east-1a | subnet-0262079802cdee9d1 | Private 2 (data) |
| ronnie-private2-b | 10.193.22.0/24 | us-east-1b | subnet-0448c5f355359a0c9 | Private 2 (data) |
| ronnie-private2-c | 10.193.23.0/24 | us-east-1c | subnet-07387f7495b6384c3 | Private 2 (data) |

## Cleanup

Done 2026-12-01: terminated all three instances, then deleted the security group, all nine subnets, both route tables, the IGW (detached first), and the VPC. Leftover check: only the default VPC remains, with 0 instances, 0 EBS volumes, 0 Elastic IPs, and 0 NAT gateways.

(An earlier 2026-11-26 run used only the three public subnets; it was also fully cleaned up.)

## BAM (Week 7 extra credit, now required in Week 9)

Everything for BAM_7.x is in [`bam7/`](bam7/). Evidence screenshots are in `screenshots/`: `BAM_7.1.jpg`, `BAM_7.2a.jpg`, `BAM_7.2b.jpg`, `BAM_7.3a.jpg` and `BAM_7.7.jpg` (taken 2026-12-17, 5:45–5:48 AM CST), and `BAM_7.4.jpg` and `BAM_7.5.jpg` (2026-12-20). `BAM_7.6.jpg` is still to come. Every BAM screenshot was taken on my Mac, with no EC2 instance, so there's no instance ID line. Each one shows the macOS menu-bar clock, and the terminal shots also show `whoami && date`.

### BAM_7.1: check my math with Python

[`bam7/check_my_vpc.py`](bam7/check_my_vpc.py) holds my plan (10.193.0.0/16, 9 subnets). Theo's original values printed `PLAN OK` first, then mine did: 3 public, 6 private, 2,259 AWS-usable addresses.

- **By hand first:** public-a 10.193.1.0/24 and private2-b 10.193.22.0/24 are both /24. A /24 means 24 network bits, so the mask is 255.255.255.0. That leaves 8 host bits, so 2^8 = 256 addresses, minus the 5 AWS reserves (.0, .1, .2, .3 and .255), which gives **251 usable**. The usable range runs .4–.254. The script printed exactly that for both, so neither of us was wrong.
- **Break it on purpose:** I changed private2-c to `10.193.22.128/25`, which sits inside private2-b. The script printed:
  `  - private2-b 10.193.22.0/24 OVERLAPS private2-c 10.193.22.128/25`
  and `PLAN FAILED`. I then put it back to 10.193.23.0/24.

### BAM_7.2: plan the build in Jira

Space **SEIR-Net_RonnieBaker**, key **SN** (team-managed Scrum, Estimation = Story points), site rcwbaker.atlassian.net.

| Key | Type | Summary | Story points |
|-----|------|---------|--------------|
| SN-1 | Epic | Build us-east-1 VPC (10.193.0.0/16) | — |
| SN-2 | Story | As the public tier, I need 3 public subnets in 3 AZs with a route to the Internet Gateway so the web servers can be reached from the internet | 3 |
| SN-3 | Story | As the application tier, I need 3 private subnets in 3 AZs so the app survives an AZ outage without being reachable from the internet | 3 |
| SN-4 | Story | As the data tier, I need 3 private subnets in 3 AZs so the databases are isolated from the internet and from a single AZ failure | 3 |
| SN-5 | Story | As the network owner, I need the shared VPC, Internet Gateway and route tables in place so every tier has a home and the right routes | 2 |
| SN-6 | Task | [Shared] VPC ronnie-vpc — 10.193.0.0/16 — us-east-1 | 2 |
| SN-7 | Task | [Shared] Internet Gateway ronnie-igw — attach to ronnie-vpc | 1 |
| SN-8 | Task | [Public] Route table ronnie-public-rt — 0.0.0.0/0 -> IGW | 1 |
| SN-9 | Task | [Private] Route table ronnie-private-rt — local only | 1 |
| SN-10 | Task | [Public] Subnet ronnie-public-a — 10.193.1.0/24 — us-east-1a | 1 |
| SN-11 | Task | [Public] Subnet ronnie-public-b — 10.193.2.0/24 — us-east-1b | 1 |
| SN-12 | Task | [Public] Subnet ronnie-public-c — 10.193.3.0/24 — us-east-1c | 1 |
| SN-13 | Task | [Private1] Subnet ronnie-private1-a — 10.193.11.0/24 — us-east-1a | 1 |
| SN-14 | Task | [Private1] Subnet ronnie-private1-b — 10.193.12.0/24 — us-east-1b | 1 |
| SN-15 | Task | [Private1] Subnet ronnie-private1-c — 10.193.13.0/24 — us-east-1c | 1 |
| SN-16 | Task | [Private2] Subnet ronnie-private2-a — 10.193.21.0/24 — us-east-1a | 1 |
| SN-17 | Task | [Private2] Subnet ronnie-private2-b — 10.193.22.0/24 — us-east-1b | 1 |
| SN-18 | Task | [Private2] Subnet ronnie-private2-c — 10.193.23.0/24 — us-east-1c | 1 |
| SN-19 | Task | CR: Build us-east-1 VPC 10.193.0.0/16 (label `change-request`, blocks SN-6) | 2 |
| SN-20 | Task | Teardown: no lab VPCs left in my AWS account (label `teardown`, due 2026-12-22) | 1 |

Every story and task has SN-1 as its parent. Every subnet task lists its CIDR, mask, AZ, total and usable addresses, route table and auto-assign setting.

### BAM_7.3: change request, reviewed by a classmate

- **CR key:** SN-19. It has all seven headings and the `change-request` label, and it blocks SN-6.
- **Reviewer:** _(classmate name)_
- **Their question and my answer:** _(to fill in after review)_
- **The CR I reviewed:** _(classmate name, CR key, my question)_

### BAM_7.4: finish the design, then roll it all back

[`bam7/bam74_build.sh`](bam7/bam74_build.sh) builds in the CR's implementation order: VPC → IGW → both route tables → 3 public subnets → 6 private subnets. It saves every ID to `bam74_ids.env`. [`bam7/bam74_teardown.sh`](bam7/bam74_teardown.sh) runs the rollback plan: subnets → route tables → detach and delete the IGW → VPC. Then it lists the VPCs that are left. No NAT gateway and no Elastic IP, so nothing bills by the hour.

- **Built:** 2026-12-20, 07:02 CST, with `bam74_build.sh` ([log](bam7/bam74_build.log)). Screenshot: [`BAM_7.4.jpg`](screenshots/BAM_7.4.jpg) (Resource map: 9 subnets, ronnie-public-rt, ronnie-private-rt, the main route table, ronnie-igw; clock 7:05 AM). **Note:** SN-19 did not yet have a classmate's APPROVED when I built this, so it was built before approval, against the assignment's advice for BAM_7.3 users.
- **Wrong or missing in the plan:** nothing failed. The Resource map shows a **third** route table (the VPC's main route table, `rtb-01498fa927efed999`, no associations) that my plan didn't list, because AWS creates it with every VPC. What I double-checked: every subnet CIDR against the AZ letter (last digit 1/2/3 = a/b/c), and that only ronnie-public-rt gets 0.0.0.0/0. Also that AWS won't delete a VPC while subnets, a non-default route table or an attached IGW still exist, which is why the teardown goes in that order.
- **VPC ID:** `vpc-06edd4a6a723448ba` (10.193.0.0/16, us-east-1)
- **How I deleted it:** `bam74_teardown.sh` at 07:05 CST ([log](bam7/bam74_teardown.log)), in the rollback order: the 9 subnets, then the two route tables I created, then detach and delete the IGW, then the VPC (which also removes the main route table). AWS refused nothing, because each dependency was gone before the next delete. Afterwards only the default VPC (172.31.0.0/16) was left in us-east-1.

### BAM_7.5: schedule the teardown in Jira

Ticket **SN-20**. It has the `teardown` label, is due **2026-12-22** (12:00 PM Eastern, written in the description), and has 1 story point. [`bam7/teardown_check.sh`](bam7/teardown_check.sh) checks the DONE WHEN list in both regions I used. On 2026-12-17 at 05:36 CST it found 0 non-default VPCs, 0 balerica-vpc, 0 instances, 0 NAT gateways, 0 Elastic IPs and 0 EBS volumes in both us-east-1 and eu-west-1.

Final check on **2026-12-20 at 07:50 CST**, after the BAM_7.4 rollback and class-lab runs 08–14 ([log](bam7/teardown_check_2026-12-20.log)): 0 non-default VPCs, 0 balerica-vpc, 0 instances, 0 NAT gateways, 0 Elastic IPs and 0 EBS volumes in both regions. I added that as a comment on SN-20 and moved it to **Done**. Screenshot: [`BAM_7.5.jpg`](screenshots/BAM_7.5.jpg) (due date, `teardown` label, description, comment, Done, story point estimate 1, clock 7:52 AM). Runs 15–21 will be built and destroyed on Dec 21; I'll re-run the check afterwards and add a second comment.

### BAM_7.6: plan as code

[`bam7/vpc_to_jira.py`](bam7/vpc_to_jira.py) sits next to `check_my_vpc.py`. Its target space is **SEIR-NetCode_RonnieBaker**, key **SNC**. The `--dry-run` prints 1 epic and 14 tasks: the VPC, the IGW, 3 route tables and 9 subnets.

- **Hand-typed vs script:** the script creates **one route table per tier**: public, private1 and private2. My design (and SN-9) uses **one shared private route table** for both private tiers, since they have the same local-only route. The script also leaves the AZ out of every subnet task. So my hand-typed SN tasks match the real design more closely, while the script's numbers can't contain arithmetic mistakes.
- **Where to add AZs:** in `build_items()`. For example, read the AZ from the subnet name's letter (`-a` → `us-east-1a`) and add it to the subnet task's summary and description.
- **Why save `vpc-jira-import.json` after every ticket:** if the run stops halfway (network error, 4xx), the file still lists every key that was really created. The run-once guard then refuses to run again, so a rerun can't make duplicates, and I know exactly where it stopped.

### BAM_7.7: runbook Steps 0–3

I'm on the **macOS** row of the Step 0 table. Apple's `/bin/bash` is 3.2, which the runbook warns crashes the script with `bad substitution`. Homebrew Bash 5.3 (`/opt/homebrew/bin/bash`) is first on my PATH, so `bash --version` reports 5.3. I'll run the script as `/opt/homebrew/bin/bash create_balerica_vpc.sh`. I used AWS CLI 2.38.1, profile `seirfoundations` (IAM user AWSCLI). I downloaded the script with curl from the raw URL (3,490 bytes, first line `#!/usr/bin/env bash`), and `bash -n` passed with no output. No CRLF problems.
