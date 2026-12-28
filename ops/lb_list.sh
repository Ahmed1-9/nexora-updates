#!/bin/bash
set -u
T=$(curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed 's/.*"access_token":"\([^"]*\)".*/\1/')
if [ ${#T} -lt 20 ]; then echo "TOKEN FAILED len=${#T}"; exit 1; fi
python3 - "$T" <<'PY'
import sys,json,urllib.request
T=sys.argv[1]; BASE="https://firestore.googleapis.com/v1/projects/nexora-cbe01/databases/(default)/documents"
def call(url):
    r=urllib.request.Request(url, headers={'Authorization':'Bearer '+T})
    try:
        with urllib.request.urlopen(r, timeout=60) as resp: return json.loads(resp.read().decode() or '{}')
    except urllib.error.HTTPError as e: return {"__err":e.code,"body":e.read().decode()[:200]}
def rows(key):
    out=[];tok=None
    while True:
        u=f"{BASE}/daily_leaderboard/{key}/users?pageSize=100"+(f"&pageToken={tok}" if tok else "")
        r=call(u)
        if "__err" in r: print(" ",key,"ERR",r); return out
        for d in r.get("documents",[]):
            f=d.get("fields",{})
            out.append((f.get("name",{}).get("stringValue"), int(f.get("count",{}).get("integerValue","0")), d["name"].split("/")[-1]))
        tok=r.get("nextPageToken")
        if not tok: break
    return out
def cols():
    r=call(f"{BASE}/daily_leaderboard?pageSize=100")
    return [d["name"].split("/")[-1] for d in r.get("documents",[])]
print("period docs:", cols())
for k in ("2026-12-28","2026-12-27","week_2026-W53","week_2026-W52"):
    rs=rows(k)
    print(k, len(rs), sorted(rs, key=lambda x:-x[1]))
PY
