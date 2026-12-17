#!/usr/bin/env bash
# BAM_7.5 DONE WHEN check — every region I used (us-east-1 Week 7, eu-west-1 Terraform labs).
export AWS_PROFILE="${AWS_PROFILE:-seirfoundations}" AWS_PAGER=""
for r in us-east-1 eu-west-1; do
  echo "== $r  ($(date '+%Y-%m-%d %H:%M %Z'))"
  echo "non-default VPCs : $(aws ec2 describe-vpcs --region $r --filters Name=is-default,Values=false --query 'length(Vpcs)')"
  echo "balerica-vpc     : $(aws ec2 describe-vpcs --region $r --filters Name=tag:Name,Values=balerica-vpc --query 'length(Vpcs)')"
  echo "instances (not terminated): $(aws ec2 describe-instances --region $r --filters Name=instance-state-name,Values=pending,running,stopping,stopped --query 'length(Reservations[].Instances[])')"
  echo "NAT gateways (live): $(aws ec2 describe-nat-gateways --region $r --filter Name=state,Values=pending,available --query 'length(NatGateways)')"
  echo "Elastic IPs      : $(aws ec2 describe-addresses --region $r --query 'length(Addresses)')"
  echo "EBS volumes      : $(aws ec2 describe-volumes --region $r --query 'length(Volumes)')"
done
