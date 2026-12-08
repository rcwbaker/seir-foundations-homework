# Lesson 4 — VPC: Draw the Map Before You Build the City

**Student:** Ronnie Baker  
**Time zone:** America/Chicago  
**Week:** 7 (Assigned Tue 11/24/26, Due Tue 12/1/26 12:00 PM ET)  
**Assignment:** [SEIR-Foundations / module1/lesson4_vpc](https://github.com/BalericaAI/SEIR-Foundations/blob/main/module1/lesson4_vpc/homework/lab4.0_wk7_homework.md)

**My VPC:** `10.193.0.0/16` (`ronnie-vpc`) in **us-east-1** (us-east-1a / 1b / 1c)

## Checklist

| Item | File | Done? |
|------|------|-------|
| Bahga section 2.6 | — | Yes |
| `RFC_1918_Explanation.md` | — | Yes |
| Maarek SAA Section 27 (quiz: 23/23) | [`Maarek_Section27_quiz.jpg`](screenshots/Maarek_Section27_quiz.jpg) | Yes |
| Subnet Mask - Explained video | — | Yes |
| Professor Messer Network+ 1.6 and 1.7 | — | Yes |
| Network architecture | [`network_architecture_RonnieBaker.txt`](network_architecture_RonnieBaker.txt) | Yes |
| Class EC2 lab in my VPC: port 80, one per public subnet | [`public_subnet_a.jpg`](screenshots/public_subnet_a.jpg), [`public_subnet_b.jpg`](screenshots/public_subnet_b.jpg), [`public_subnet_c.jpg`](screenshots/public_subnet_c.jpg) | Yes |
| EC2 instance table (below) | in this README | Yes |
| Notes: how I put each EC2 in a different subnet | [`lesson4_notes.md`](lesson4_notes.md) | Yes |
| Cisco Binary Game | [`binary_game_high_score.jpg`](screenshots/binary_game_high_score.jpg) | Yes |
| Subnetting practice (20 questions) | [`subnetting_practice_RonnieBaker.txt`](subnetting_practice_RonnieBaker.txt) | Yes |

- **Binary game high score:** 9,850 (Level 4)
- **Subnetting first-try score:** 13 / 20. **Question that took longest:** Q18 (full subnet architecture design: 3 public + 6 private subnets in 10.50.0.0/16)
- **VPC CIDR and region:** 10.193.0.0/16, us-east-1
- **Hardest part of the design:** The tricky part was keeping the address plan readable while still leaving room to grow. I used the third octet as a code (1–3 public, 11–13 app, 21–23 data, last digit = AZ), so any IP tells you its tier and AZ at a glance. The large unused gaps between tiers mean new subnets can be added later without renumbering.

## EC2 instances — class lab in my VPC

My VPC `vpc-042623eee14e52b2a` (10.193.0.0/16) had all **9 subnets** from my design: 3 public and 6 private. See [`lesson4_notes.md`](lesson4_notes.md) for the full subnet list.

| Instance | Date (local) | Time zone | AZ | Public subnet (from my design) | Public Host IP | VPC ID | Instance ID | Public IPv4 DNS | Screenshot | Terminated? |
|----------|--------------|-----------|----|--------------------------------|----------------|--------|-------------|-----------------|------------|-------------|
| A | 2026-12-01 | America/Chicago | us-east-1a | 10.193.1.0/24 | 44.220.92.229 | vpc-042623eee14e52b2a | i-05b9abddc84b73b9c | ec2-44-220-92-229.compute-1.amazonaws.com | [`public_subnet_a.jpg`](screenshots/public_subnet_a.jpg) | Yes |
| B | 2026-12-01 | America/Chicago | us-east-1b | 10.193.2.0/24 | 3.85.231.68 | vpc-042623eee14e52b2a | i-03f3d8e6ec397cb3f | ec2-3-85-231-68.compute-1.amazonaws.com | [`public_subnet_b.jpg`](screenshots/public_subnet_b.jpg) | Yes |
| C | 2026-12-01 | America/Chicago | us-east-1c | 10.193.3.0/24 | 98.88.70.75 | vpc-042623eee14e52b2a | i-0518c11c337a5dfe5 | ec2-98-88-70-75.compute-1.amazonaws.com | [`public_subnet_c.jpg`](screenshots/public_subnet_c.jpg) | Yes |

Public Host IP is each instance's public IPv4 address (the column Theo asked to replace "Private IPv4", 2026-12-06). For reference, the private IPs were 10.193.1.195 (A), 10.193.2.198 (B) and 10.193.3.219 (C). Screenshots taken 2026-12-01 about 8:10 AM CT. All three instances were terminated afterwards. The security group, all 9 subnets, both route tables, the IGW, and the VPC were deleted. A final check found only the default VPC, with 0 instances, 0 volumes, 0 Elastic IPs, and 0 NAT gateways.

An earlier run on 2026-11-26 used only the 3 public subnets. I rebuilt it on 2026-12-01 with all 9 subnets to match the assignment.
