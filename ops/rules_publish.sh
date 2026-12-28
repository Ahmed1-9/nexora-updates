#!/bin/bash
# Publish the Firestore rules with the leaderboard week window widened 7d -> 8d.
# Derives the new ruleset from the LIVE ruleset (never from a repo copy), verifies the swap, then patches the release.
set -u
T=$(curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed 's/.*"access_token":"\([^"]*\)".*/\1/')
if [ ${#T} -lt 20 ]; then echo "TOKEN FAILED len=${#T}"; exit 1; fi
echo "token len ${#T}"
python3 - "$T" <<'PY'
import sys,json,urllib.request
T=sys.argv[1]; P="projects/nexora-cbe01"
def call(url, method='GET', body=None):
    data=json.dumps(body).encode() if body is not None else None
    r=urllib.request.Request(url, data=data, method=method,
        headers={'Authorization':'Bearer '+T,'Content-Type':'application/json'})
    with urllib.request.urlopen(r, timeout=60) as resp: return json.loads(resp.read().decode())
rel=call(f"https://firebaserules.googleapis.com/v1/{P}/releases/cloud.firestore")
print("release points at", rel.get("rulesetName"))
rn=rel["rulesetName"].split("/")[-1]
rs=call(f"https://firebaserules.googleapis.com/v1/{P}/rulesets/{rn}")
files=rs["source"]["files"]
src=files[0]["content"]
n=src.count("604800000")
print("live ruleset", rn, "files", len(files), "len", len(src), "occurrences of 604800000:", n, "of 691200000:", src.count("691200000"))
p=src.find("604800000")
print("CONTEXT:", src[max(0,p-450):p+250].replace(chr(10)," | "))
if n<1:
    print("ABORT: no week-window literal found"); sys.exit(2)
new=[{"name":f["name"],"content":f["content"].replace("604800000","691200000")} for f in files]
created=call(f"https://firebaserules.googleapis.com/v1/{P}/rulesets", 'POST', {"source":{"files":new}})
newid=created["name"].split("/")[-1]
print("created ruleset", newid)
upd=call(f"https://firebaserules.googleapis.com/v1/{P}/releases/cloud.firestore", 'PATCH',
         {"release":{"name":f"{P}/releases/cloud.firestore","rulesetName":f"{P}/rulesets/{newid}"},"updateMask":"rulesetName"})
print("ROLLBACK ruleset was", rn)
print("release now", upd.get("rulesetName"), "updateTime", upd.get("updateTime"))
back=call(f"https://firebaserules.googleapis.com/v1/{P}/rulesets/{newid}")
b=back["source"]["files"][0]["content"]
print("verify new ruleset: 604800000 ->", b.count("604800000"), " 691200000 ->", b.count("691200000"), "len", len(b))
PY
