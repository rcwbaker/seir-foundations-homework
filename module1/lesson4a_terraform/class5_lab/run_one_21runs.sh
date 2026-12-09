#!/bin/bash
# run_one.sh NN up|down   (one of the 21 class-lab runs: files 0-5, local state, no backend, no outputs)
#
# up:   fresh copy of the template, find-and-replace app1 -> runNN and 10.32. -> 10.(192+NN).
#       IPAD: init (first run) -> plan -out -> show (saved as text) -> check 18 to add -> apply that plan
# down: reviewed destroy: plan -destroy -out -> check 18 to destroy -> apply -> state list must be empty
set -euo pipefail
NN=$(printf %02d "$((10#$1))"); OCT=$((192 + 10#$NN))
DIR="$(cd "$(dirname "$0")" && pwd)"; cd "$DIR"
export AWS_PROFILE=seirfoundations
counts() { terraform show -json "$1" | python3 -c '
import json,sys
d=json.load(sys.stdin); ch=[r["change"]["actions"] for r in d.get("resource_changes",[])]
print(sum(a==["create"] for a in ch), sum(a==["update"] for a in ch), sum(a==["delete"] for a in ch))'; }

if [ "$2" = up ]; then
  rm -f ./*.tf; cp _template/*.tf .
  sed -i '' -e "s/app1/run$NN/g" -e "s/10\.32\./10.$OCT./g" ./*.tf
  [ -d .terraform ] || terraform init -input=false -no-color > /dev/null
  echo "$(whoami) | $(date) | run$NN | 10.$OCT.0.0/16"
  PLAN="tfplan-$(date +%s)"
  terraform plan -input=false -no-color -out="$PLAN.plan" > /dev/null
  mkdir -p "runs/run$NN"
  terraform show -no-color "$PLAN.plan" > "runs/run$NN/$PLAN.txt"
  C=$(counts "$PLAN.plan"); echo "plan: add/change/destroy = $C  -> runs/run$NN/$PLAN.txt"
  [ "$C" = "18 0 0" ] || { echo "STOP: plan is not 18 to add, 0 to change, 0 to destroy"; exit 1; }
  terraform apply -input=false -no-color "$PLAN.plan" | grep -E "Apply complete"
  rm -f "$PLAN.plan"
  terraform state show -no-color "aws_vpc.run$NN" | grep -E '^ +id +=' | sed 's/ //g'
elif [ "$2" = down ]; then
  terraform plan -destroy -input=false -no-color -out=destroy.plan > /dev/null
  C=$(counts destroy.plan); echo "destroy plan: add/change/destroy = $C"
  [ "$C" = "0 0 18" ] || { echo "STOP: destroy plan is not 18 to destroy"; exit 1; }
  terraform apply -input=false -no-color destroy.plan | grep -E "Apply complete|Destroy complete"
  rm -f destroy.plan
  echo "state list entries: $(terraform state list | wc -l | tr -d ' ')"
fi
