#!/usr/bin/env bash
# Prints what a BAM_7 screenshot needs. Usage: ./show.sh 7.1 | 7.5 | 7.7
# Then take the screenshot with the macOS menu-bar clock visible (not in full-screen mode).
cd "$(dirname "$0")"; export AWS_PROFILE="${AWS_PROFILE:-seirfoundations}" AWS_PAGER=""
p(){ printf '\033[32m%s\033[0m $ %s\n' "$(whoami)@mac" "$1"; }
clear; p 'whoami && date'; whoami && date
case "$1" in
  7.1) p 'python3 check_my_vpc.py'; python3 check_my_vpc.py ;;
  7.5) p './teardown_check.sh'; ./teardown_check.sh ;;
  7.7) p 'aws --version'; aws --version
       p 'aws sts get-caller-identity   (account masked)'; aws sts get-caller-identity | sed -E 's/[0-9]{12}/XXXXXXXXXXXX/g; s/"UserId": "[A-Z0-9]+"/"UserId": "masked"/'
       p 'bash --version | head -1'; bash --version | head -1
       [[ -f create_balerica_vpc.sh ]] || curl -fsSL -o create_balerica_vpc.sh https://raw.githubusercontent.com/BalericaAI/SEIR-Foundations/main/module1/lesson4_vpc/create_balerica_vpc.sh
       p 'bash -n create_balerica_vpc.sh && echo "SYNTAX OK"'; bash -n create_balerica_vpc.sh && echo "SYNTAX OK" ;;
  *) echo "usage: ./show.sh 7.1|7.5|7.7" ;;
esac
