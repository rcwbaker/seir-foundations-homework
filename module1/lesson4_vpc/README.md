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

| Instance | Date (local) | Time zone | AZ | Public subnet (from my design) | Private IPv4 | VPC ID | Instance ID | Public IPv4 DNS | Screenshot | Terminated? |
|----------|--------------|-----------|----|--------------------------------|--------------|--------|-------------|-----------------|------------|-------------|
| A | 2026-11-26 | America/Chicago | us-east-1a | 10.193.1.0/24 | 10.193.1.132 | vpc-019b03236a38d3e55 | i-0358bd4cdb2719813 | ec2-3-234-143-39.compute-1.amazonaws.com | `screenshots/public_subnet_a.jpg` | Yes |
| B | 2026-11-26 | America/Chicago | us-east-1b | 10.193.2.0/24 | 10.193.2.19 | vpc-019b03236a38d3e55 | i-085ac4451b1f6140e | ec2-44-204-29-207.compute-1.amazonaws.com | `screenshots/public_subnet_b.jpg` | Yes |
| C | 2026-11-26 | America/Chicago | us-east-1c | 10.193.3.0/24 | 10.193.3.29 | vpc-019b03236a38d3e55 | i-07b0117c47a09351b | ec2-54-224-72-59.compute-1.amazonaws.com | `screenshots/public_subnet_c.jpg` | Yes |

Screenshots taken 2026-11-26 10:53 PM CT. All three instances were terminated afterwards. The VPC, IGW, route table, subnets, and security group were deleted, and a final check found 0 volumes, 0 Elastic IPs, and 0 NAT gateways left.
