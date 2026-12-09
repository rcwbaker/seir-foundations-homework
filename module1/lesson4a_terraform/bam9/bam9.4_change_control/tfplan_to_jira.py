#!/usr/bin/env python3
"""BAM_9.4 — post a Terraform network plan to Jira as a change request BEFORE applying it.

Usage (run from the Terraform folder that has the saved plan):
    terraform plan -out=network.tfplan
    python3 tfplan_to_jira.py network.tfplan

Needs these environment variables (never commit them):
    JIRA_BASE      e.g. https://rcwbaker.atlassian.net
    JIRA_EMAIL     the Atlassian account email
    JIRA_API_TOKEN API token from id.atlassian.com/manage-profile/security/api-tokens
    JIRA_PROJECT   project key, e.g. SAGA

What it does:
    1. Runs `terraform show -no-color <plan>` and saves the text as
       change_control/network-plan-<epoch>.txt (this exact file is what gets approved).
    2. Creates a Jira issue (Create issue API) whose summary has the plan counts.
    3. Attaches the plan text to the issue (Add attachment API).
    4. Prints the issue key; tf_apply_if_approved.py uses it later.
"""
import base64, json, os, subprocess, sys, time, urllib.request, uuid

def env(name):
    v = os.environ.get(name)
    if not v:
        sys.exit(f"Missing environment variable {name}")
    return v

def jira(method, path, body=None, headers=None):
    base, email, token = env("JIRA_BASE"), env("JIRA_EMAIL"), env("JIRA_API_TOKEN")
    auth = base64.b64encode(f"{email}:{token}".encode()).decode()
    h = {"Authorization": f"Basic {auth}", "Accept": "application/json"}
    h.update(headers or {})
    req = urllib.request.Request(base.rstrip("/") + path, data=body, method=method, headers=h)
    with urllib.request.urlopen(req) as r:
        return json.loads(r.read() or b"null")

def plan_counts(plan):
    d = json.loads(subprocess.check_output(["terraform", "show", "-json", plan]))
    acts = [r["change"]["actions"] for r in d.get("resource_changes", [])]
    return (sum(a == ["create"] for a in acts), sum(a == ["update"] for a in acts),
            sum(a == ["delete"] for a in acts), sum(a == ["delete", "create"] or a == ["create", "delete"] for a in acts))

def main():
    if len(sys.argv) != 2:
        sys.exit("usage: tfplan_to_jira.py <saved plan file>")
    plan = sys.argv[1]
    text = subprocess.check_output(["terraform", "show", "-no-color", plan])
    os.makedirs("change_control", exist_ok=True)
    path = f"change_control/network-plan-{int(time.time())}.txt"
    with open(path, "wb") as f:
        f.write(text)
    add, change, destroy, replace = plan_counts(plan)
    summary = f"CHANGE: terraform apply {os.path.basename(os.getcwd())} ({add} add, {change} change, {destroy} destroy, {replace} replace)"
    desc = {"type": "doc", "version": 1, "content": [{"type": "paragraph", "content": [{"type": "text", "text":
            f"Saved plan {plan}. Plan text attached ({os.path.basename(path)}). "
            f"Approve by moving this ticket to Approved. The apply script only runs the plan whose text matches the attachment byte for byte."}]}]}
    issue = jira("POST", "/rest/api/3/issue", json.dumps({"fields": {
        "project": {"key": env("JIRA_PROJECT")}, "summary": summary,
        "issuetype": {"name": "Task"}, "description": desc, "labels": ["change-request", "terraform"]}}).encode(),
        {"Content-Type": "application/json"})
    key = issue["key"]
    boundary = uuid.uuid4().hex
    body = (f"--{boundary}\r\nContent-Disposition: form-data; name=\"file\"; filename=\"{os.path.basename(path)}\"\r\n"
            f"Content-Type: text/plain\r\n\r\n").encode() + text + f"\r\n--{boundary}--\r\n".encode()
    jira("POST", f"/rest/api/3/issue/{key}/attachments", body,
         {"Content-Type": f"multipart/form-data; boundary={boundary}", "X-Atlassian-Token": "no-check"})
    print(f"Created {key}: {summary}\nAttached {path}\nNext: get it Approved, then run tf_apply_if_approved.py {key} {plan}")

if __name__ == "__main__":
    main()
