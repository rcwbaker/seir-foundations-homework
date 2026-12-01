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
