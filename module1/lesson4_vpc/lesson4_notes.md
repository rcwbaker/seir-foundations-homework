# Lesson 4 Notes — VPC

## How I put each EC2 in a different public subnet

I built `ronnie-vpc` (10.193.0.0/16) in us-east-1 with three public subnets: `ronnie-public-a` 10.193.1.0/24 in us-east-1a, `ronnie-public-b` 10.193.2.0/24 in us-east-1b, and `ronnie-public-c` 10.193.3.0/24 in us-east-1c. I built it with the AWS CLI. The subnet is what places an instance: `run-instances --subnet-id`, which is the same choice as **Network settings → Edit → VPC, then Subnet** in the console launch wizard. For instance A I picked `ronnie-vpc` and `ronnie-public-a`, for B `ronnie-public-b`, and for C `ronnie-public-c`, so each landed in a different subnet and AZ. The AZ follows from the subnet, because a subnet lives in exactly one AZ. That's why I never pick the AZ separately.

To get a public IPv4 address I set auto-assign public IP on each launch (`--associate-public-ip-address`, the console's **Auto-assign public IP = Enable**), and also turned on "auto-assign public IPv4" on the three public subnets. Before the port 80 page could load I needed four things. First, an Internet Gateway attached to the VPC. Second, a public route table with `0.0.0.0/0 → igw` associated with all three public subnets. Third, **DNS hostnames** enabled on the VPC, so the instances got a Public IPv4 DNS name. Fourth, a security group *in my VPC* (`ronnie-web-sg`) allowing HTTP 80 from my IP only. The default VPC's security groups don't show up for a different VPC, so I had to create a new one.

What went wrong: Chrome's "always use secure connections" setting rewrote `http://` to `https://`. Port 443 was blocked by my security group, so the request just hung until it timed out instead of falling back to http. I fixed it by allowing 443 from my IP too. Nothing listens on 443, so Chrome gets an immediate refusal and drops back to the http page. Typing `http://` explicitly and adding a site exception also works. The private IPs confirmed each placement: A got 10.193.1.132, B got 10.193.2.19, and C got 10.193.3.29, each inside its matching /24.

## Build summary

| Resource | ID / value |
|---|---|
| VPC | `vpc-019b03236a38d3e55` — 10.193.0.0/16, DNS hostnames on |
| Internet Gateway | `igw-043034fc3817b04dc` |
| Public route table | `rtb-006239ccd5e345249` — 0.0.0.0/0 → IGW, associated with A/B/C |
| Public subnet A | `subnet-0bea7a00710f56a0d` — 10.193.1.0/24, us-east-1a |
| Public subnet B | `subnet-08bf4d23ac5de396f` — 10.193.2.0/24, us-east-1b |
| Public subnet C | `subnet-04343f915fdd3f251` — 10.193.3.0/24, us-east-1c |
| Security group | `sg-0389d23b7933a4b07` — 80 (and 443, see above) from my IP /32 |
| AMI / type | Amazon Linux 2023 (latest SSM alias), t3.micro, IMDSv2 required, User data = `seir_ec2_userdata.sh` |

## Cleanup

Done 2026-11-26: terminated all three instances, then deleted the security group, the three subnets, the public route table, the IGW (detached first), and the VPC. Leftover check: only the default VPC remains, with 0 EBS volumes, 0 Elastic IPs, and 0 NAT gateways.
