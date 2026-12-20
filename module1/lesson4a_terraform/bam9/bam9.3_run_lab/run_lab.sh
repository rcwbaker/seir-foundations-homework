#!/usr/bin/env bash
# BAM_9.3 — run_lab.sh: automate one of the 21 class-lab runs, with a human at every gate.
#
# Usage:   ./run_lab.sh <run number 1-21> [path to class5_21runs folder]
# Example: ./run_lab.sh 4 ../../class5_21runs
#
# What it does (IPAD = init -> plan -> apply -> destroy):
#   1. Copies the clean template (files 0-5) and does the find-and-replace for this run:
#        app1 -> runNN      (resource names + Name tags)
#        10.32. -> 10.(192+NN).   (run01 = 10.193 = my Week 7 CIDR, run21 = 10.213)
#   2. init (first time only), plan -out=tfplan-<epoch>.plan, show it as text.
#   3. GATE: I read the plan summary. It must be 18 to add, 0 to change, 0 to destroy.
#   4. GATE: apply the saved plan (no re-plan, so what I approved is what runs).
#   5. GATE: I take the Resource map screenshot, then confirm.
#   6. GATE: reviewed destroy plan (must be 18 to destroy), then apply it.
#   7. Writes one row to run_log.md so every run leaves a paper trail.
#
# Safety rules baked in:
#   - Nothing is applied without me typing "yes" at the gate.
#   - The script refuses to continue if a plan is not exactly the expected count.
#   - pwd is printed before every destroy, so I can see I'm not in the class5 folder.
#   - A daily counter stops me after 7 runs in one calendar day (class rule).

set -euo pipefail

RUN=${1:?usage: run_lab.sh <run 1-21> [class5_21runs dir]}
LAB=${2:-$(pwd)}
NN=$(printf %02d "$((10#$RUN))")
OCT=$((192 + 10#$NN))
LOG="$LAB/run_log.md"
export AWS_PROFILE=${AWS_PROFILE:-seirfoundations}

cd "$LAB"

gate() {                       # stop until a human types exactly "yes"
  local msg=$1 ans
  printf '\n\033[1;33mGATE:\033[0m %s\nType yes to continue (anything else stops): ' "$msg"
  read -r ans
  [ "$ans" = yes ] || { echo "Stopped at gate. Nothing else was changed."; exit 1; }
}

counts() {                     # add / change / destroy counts from a saved plan
  terraform show -json "$1" | python3 -c '
import json,sys
ch=[r["change"]["actions"] for r in json.load(sys.stdin).get("resource_changes",[])]
print(sum(a==["create"] for a in ch), sum(a==["update"] for a in ch), sum(a==["delete"] for a in ch))'
}

# --- daily limit: max 7 runs per calendar day ---------------------------------
TODAY=$(date +%Y-%m-%d)
[ -f "$LOG" ] || printf '| Run | CIDR | Date | Start | End | Plan file | Plan | Apply | Destroy | Operator |\n|---|---|---|---|---|---|---|---|---|---|\n' > "$LOG"
DONE_TODAY=$(grep -c "| $TODAY |" "$LOG" || true)
if [ "$DONE_TODAY" -ge 7 ]; then echo "Already 7 runs logged for $TODAY. Come back tomorrow."; exit 1; fi

echo "== run$NN  CIDR 10.$OCT.0.0/16  ($DONE_TODAY runs logged today)"
whoami && date
START=$(date +%H:%M:%S)

# --- I: fresh copy + find-and-replace -----------------------------------------
rm -f ./*.tf
cp _template/*.tf .
sed -i.bak -e "s/app1/run$NN/g" -e "s/10\.32\./10.$OCT./g" ./*.tf && rm -f ./*.bak
grep -h -E 'cidr_block += "10\.' 1-VPC.tf
[ -d .terraform ] || terraform init -input=false

# --- P: plan to a file, save the text -----------------------------------------
PLAN="tfplan-$(date +%s)"
terraform plan -input=false -out="$PLAN.plan" > /dev/null
mkdir -p "runs/run$NN"
terraform show -no-color "$PLAN.plan" > "runs/run$NN/$PLAN.txt"
C=$(counts "$PLAN.plan")
echo "Plan saved: runs/run$NN/$PLAN.txt  -> add/change/destroy = $C"
[ "$C" = "18 0 0" ] || { echo "Plan is not 18 to add. Stopping."; rm -f "$PLAN.plan"; exit 1; }
# Apply gate: I must type the run name itself (not just "yes"), so a stray "yes"
# from muscle memory or a pipe can't apply the wrong run.
printf '\n\033[1;33mGATE:\033[0m Plan says 18 to add, 0 to change, 0 to destroy for run%s.\nType run%s to apply (anything else stops): ' "$NN" "$NN"
read -r ans
[ "$ans" = "run$NN" ] || { echo "Stopped at gate. Nothing was applied."; rm -f "$PLAN.plan"; exit 1; }

# --- A: apply exactly the plan I approved -------------------------------------
terraform apply -input=false "$PLAN.plan"
rm -f "$PLAN.plan"
VPC=$(terraform state show -no-color "aws_vpc.run$NN" | awk -F'"' '/^ +id +=/{print $2}')
echo "VPC $VPC is up. Open its Resource map in the console and screenshot it with the clock:"
echo "   runs/run$NN/run${NN}_resource_map.jpg"
gate "Screenshot saved for run$NN?"

# --- D: reviewed destroy -------------------------------------------------------
pwd
terraform plan -destroy -input=false -out=destroy.plan > /dev/null
D=$(counts destroy.plan)
echo "Destroy plan -> add/change/destroy = $D"
[ "$D" = "0 0 18" ] || { echo "Destroy plan is not 18 to destroy. Stopping."; rm -f destroy.plan; exit 1; }
gate "Destroy all 18 resources of run$NN?"
terraform apply -input=false destroy.plan
rm -f destroy.plan
LEFT=$(terraform state list | wc -l | tr -d ' ')
echo "State list entries left: $LEFT"

# --- log -----------------------------------------------------------------------
printf '| run%s | 10.%s.0.0/16 | %s | %s | %s | %s.txt | 18 to add | 18 added | 18 destroyed (state: %s) | %s |\n' \
  "$NN" "$OCT" "$TODAY" "$START" "$(date +%H:%M:%S)" "$PLAN" "$LEFT" "$(whoami)" >> "$LOG"
echo "Logged to run_log.md:"
tail -1 "$LOG"
echo "Run $NN complete"
