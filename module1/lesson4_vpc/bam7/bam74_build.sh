#!/usr/bin/env bash
# BAM_7.4 — build my full design (all 9 subnets) in the order of CR SN-19.
# Run ONLY after SN-19 says APPROVED. Creates nothing that bills by the hour (no NAT, no EIP).
set -euo pipefail
export AWS_PROFILE="${AWS_PROFILE:-seirfoundations}" AWS_REGION=us-east-1 AWS_PAGER=""
[[ -e bam74_ids.env ]] && { echo "STOP: bam74_ids.env exists — already built. Run bam74_teardown.sh first."; exit 1; }
tag(){ aws ec2 create-tags --resources "$1" --tags Key=Name,Value="$2" Key=lab,Value=bam7.4; }
save(){ echo "$1=$2" >> bam74_ids.env; }
VPC=$(aws ec2 create-vpc --cidr-block 10.193.0.0/16 --query Vpc.VpcId --output text); save VPC $VPC; tag $VPC ronnie-vpc
aws ec2 wait vpc-available --vpc-ids $VPC
aws ec2 modify-vpc-attribute --vpc-id $VPC --enable-dns-hostnames '{"Value":true}'
echo "SN-6  VPC  $VPC"
IGW=$(aws ec2 create-internet-gateway --query InternetGateway.InternetGatewayId --output text); save IGW $IGW; tag $IGW ronnie-igw
aws ec2 attach-internet-gateway --internet-gateway-id $IGW --vpc-id $VPC; echo "SN-7  IGW  $IGW (attached)"
PUBRT=$(aws ec2 create-route-table --vpc-id $VPC --query RouteTable.RouteTableId --output text); save PUBRT $PUBRT; tag $PUBRT ronnie-public-rt
aws ec2 create-route --route-table-id $PUBRT --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW >/dev/null; echo "SN-8  public RT  $PUBRT (0.0.0.0/0 -> $IGW)"
PRIVRT=$(aws ec2 create-route-table --vpc-id $VPC --query RouteTable.RouteTableId --output text); save PRIVRT $PRIVRT; tag $PRIVRT ronnie-private-rt
echo "SN-9  private RT  $PRIVRT (local only)"
n=10
for row in public:a:1 public:b:2 public:c:3 private1:a:11 private1:b:12 private1:c:13 private2:a:21 private2:b:22 private2:c:23; do
  IFS=: read t az o <<<"$row"
  S=$(aws ec2 create-subnet --vpc-id $VPC --cidr-block 10.193.$o.0/24 --availability-zone us-east-1$az --query Subnet.SubnetId --output text)
  save "SUB_${t}_${az}" $S; tag $S ronnie-$t-$az
  if [[ $t == public ]]; then RT=$PUBRT; aws ec2 modify-subnet-attribute --subnet-id $S --map-public-ip-on-launch; else RT=$PRIVRT; fi
  aws ec2 associate-route-table --route-table-id $RT --subnet-id $S >/dev/null
  echo "SN-$n  ronnie-$t-$az  10.193.$o.0/24  us-east-1$az  $S"; n=$((n+1))
done
echo; echo "Built. Resource map: https://us-east-1.console.aws.amazon.com/vpcconsole/home?region=us-east-1#VpcDetails:VpcId=$VPC"
