#!/usr/bin/env bash
# BAM_7.4 rollback (CR SN-19 ROLLBACK PLAN): subnets -> route tables -> IGW -> VPC, then confirm.
set -uo pipefail
export AWS_PROFILE="${AWS_PROFILE:-seirfoundations}" AWS_REGION=us-east-1 AWS_PAGER=""
[[ -e bam74_ids.env ]] || { echo "Nothing to tear down (no bam74_ids.env)."; exit 0; }
source bam74_ids.env
for v in $(compgen -v SUB_); do aws ec2 delete-subnet --subnet-id "${!v}" && echo "deleted subnet ${!v}"; done
for rt in $PUBRT $PRIVRT; do aws ec2 delete-route-table --route-table-id $rt && echo "deleted route table $rt"; done
aws ec2 detach-internet-gateway --internet-gateway-id $IGW --vpc-id $VPC && aws ec2 delete-internet-gateway --internet-gateway-id $IGW && echo "detached + deleted $IGW"
aws ec2 delete-vpc --vpc-id $VPC && echo "deleted $VPC"
mv bam74_ids.env "bam74_ids.deleted-$(date +%Y%m%d-%H%M).env"
aws ec2 describe-vpcs --query 'Vpcs[].[VpcId,CidrBlock,IsDefault]' --output table
