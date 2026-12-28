#!/bin/bash
# The shipped client reads the week list at daily_leaderboard/<isoWeekKey(new Date())>/users,
# which today is week_2026-W53 (ISO week 53 of 2026, Mon 28 Dec - Sun 3 Jan).
# Copy the three scoring rows from week_2026-W52 into week_2026-W53 without touching any uid
# that already has a W53 row (Ahmed's own live row must keep its real count).
set -u
T=$(curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed 's/.*"access_token":"\([^"]*\)".*/\1/')
if [ ${#T} -lt 20 ]; then echo "TOKEN FAILED len=${#T}"; exit 1; fi
python3 - "$T" <<'PY'
import sys,json,urllib.request,time
T=sys.argv[1]; BASE="https://firestore.googleapis.com/v1/projects/nexora-cbe01/databases/(default)/documents"
def call(url, method='GET', body=None):
    data=json.dumps(body).encode() if body is not None else None
    r=urllib.request.Request(url, data=data, method=method, headers={'Authorization':'Bearer '+T,'Content-Type':'application/json'})
    try:
        with urllib.request.urlopen(r, timeout=60) as resp: return json.loads(resp.read().decode() or '{}')
    except urllib.error.HTTPError as e:
        return {"__err": e.code, "body": e.read().decode()[:300]}
def rows(key):
    out=[]
    tok=None
    while True:
        u=f"{BASE}/daily_leaderboard/{key}/users?pageSize=100" + (f"&pageToken={tok}" if tok else "")
        r=call(u)
        if "__err" in r: print("ERR listing",key,r); return out
        for d in r.get("documents",[]):
            f=d.get("fields",{})
            out.append((d["name"].split("/")[-1], f.get("name",{}).get("stringValue"), int(f.get("count",{}).get("integerValue","0")), f))
        tok=r.get("nextPageToken")
        if not tok: break
    return out
src=rows("week_2026-W52"); dst=rows("week_2026-W53")
print("W52 rows:", [(u,n,c) for u,n,c,_ in src])
print("W53 rows before:", [(u,n,c) for u,n,c,_ in dst])
have={u for u,_,_,_ in dst}
PS=1798149600000
now=int(time.time()*1000)
for uid,name,count,f in src:
    if count<=0:
        print("skip (zero count)", uid, name); continue
    if uid in have:
        print("skip (already in W53)", uid, name); continue
    nf=dict(f)
    nf["periodStart"]={"integerValue":str(PS)}
    nf["updatedAt"]={"integerValue":str(now)}
    r=call(f"{BASE}/daily_leaderboard/week_2026-W53/users/{uid}", 'PATCH', {"fields":nf})
    if "__err" in r: print("WRITE FAIL", uid, r)
    else:
        g=r.get("fields",{})
        print("wrote", uid, name, "count", g.get("count",{}).get("integerValue"), "periodStart", g.get("periodStart",{}).get("integerValue"))
after=rows("week_2026-W53")
print("W53 rows after:", [(u,n,c) for u,n,c,_ in after])
PY
