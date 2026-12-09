#!/usr/bin/env python3
"""BAM_9.5 — apply a saved Terraform plan ONLY if its Jira change ticket is Approved
and the plan attached to the ticket matches the local plan byte for byte.

Usage:
    python3 tf_apply_if_approved.py <ISSUE-KEY> <saved plan file>

Environment variables: JIRA_BASE, JIRA_EMAIL, JIRA_API_TOKEN (same as tfplan_to_jira.py).

Gate logic:
    1. Read the ticket status. Anything other than "Approved" -> stop (exit 2), nothing applied.
    2. Download the newest network-plan-*.txt attachment and compare it to
       `terraform show -no-color <plan>` byte for byte. Different -> stop (exit 3).
    3. Only then run `terraform apply <plan>` (the saved plan, so nothing is re-planned).
    4. Comment on the ticket with the result (applied, or why it stopped).
"""
import base64, json, os, subprocess, sys, urllib.request

def env(name):
    v = os.environ.get(name)
    if not v:
        sys.exit(f"Missing environment variable {name}")
    return v

def call(method, url, body=None, headers=None, raw=False):
    email, token = env("JIRA_EMAIL"), env("JIRA_API_TOKEN")
    auth = base64.b64encode(f"{email}:{token}".encode()).decode()
    h = {"Authorization": f"Basic {auth}", "Accept": "application/json"}
    h.update(headers or {})
    req = urllib.request.Request(url, data=body, method=method, headers=h)
    with urllib.request.urlopen(req) as r:
        data = r.read()
        return data if raw else json.loads(data or b"null")

def api(path):
    return env("JIRA_BASE").rstrip("/") + path

def comment(key, text):
    body = {"body": {"type": "doc", "version": 1, "content": [{"type": "paragraph", "content": [{"type": "text", "text": text}]}]}}
    call("POST", api(f"/rest/api/3/issue/{key}/comment"), json.dumps(body).encode(), {"Content-Type": "application/json"})

def main():
    if len(sys.argv) != 3:
        sys.exit("usage: tf_apply_if_approved.py <ISSUE-KEY> <saved plan file>")
    key, plan = sys.argv[1], sys.argv[2]
    issue = call("GET", api(f"/rest/api/3/issue/{key}?fields=status,attachment"))
    status = issue["fields"]["status"]["name"]
    print(f"{key} status: {status}")
    if status.lower() != "approved":
        comment(key, f"Apply blocked: ticket status is '{status}', not Approved. Nothing was applied.")
        print("Not approved. Stopping before apply.")
        sys.exit(2)
    atts = [a for a in issue["fields"].get("attachment", []) if a["filename"].startswith("network-plan-")]
    if not atts:
        comment(key, "Apply blocked: no network-plan-*.txt attachment on the ticket.")
        sys.exit("No plan attachment found.")
    att = sorted(atts, key=lambda a: a["created"])[-1]
    approved = call("GET", att["content"], raw=True)
    local = subprocess.check_output(["terraform", "show", "-no-color", plan])
    if approved != local:
        comment(key, f"Apply blocked: local plan does not match approved attachment {att['filename']} byte for byte.")
        print("Plan text differs from the approved attachment. Stopping.")
        sys.exit(3)
    print(f"Approved and matches {att['filename']} ({len(local)} bytes). Applying the saved plan...")
    result = subprocess.run(["terraform", "apply", "-input=false", plan], text=True, capture_output=True)
    print(result.stdout[-2000:], result.stderr[-2000:])
    summary = [l for l in result.stdout.splitlines() if "Apply complete" in l]
    comment(key, ("Applied approved plan " + att["filename"] + ": " + (summary[0] if summary else "see console output"))
            if result.returncode == 0 else f"Apply FAILED (exit {result.returncode}). Check the run output.")
    sys.exit(result.returncode)

if __name__ == "__main__":
    main()
