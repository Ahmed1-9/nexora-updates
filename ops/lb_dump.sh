#!/bin/bash
TOK=$(curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed -n 's/.*"access_token": *"\([^"]*\)".*/\1/p')
[ -z "$TOK" ] && { echo NO_TOKEN; exit 1; }
TOKEN="$TOK" python3 - <<'PY'
import json,os,urllib.request
TOK=os.environ['TOKEN']
B="https://firestore.googleapis.com/v1/projects/nexora-cbe01/databases/(default)/documents"
def get(u):
    r=urllib.request.Request(u,headers={'Authorization':'Bearer '+TOK})
    return json.loads(urllib.request.urlopen(r,timeout=60).read().decode())
def dec(v):
    if 'stringValue' in v: return v['stringValue']
    if 'integerValue' in v: return int(v['integerValue'])
    if 'doubleValue' in v: return v['doubleValue']
    if 'booleanValue' in v: return v['booleanValue']
    if 'timestampValue' in v: return v['timestampValue']
    if 'mapValue' in v: return {k:dec(x) for k,x in v['mapValue'].get('fields',{}).items()}
    if 'arrayValue' in v: return [dec(x) for x in v['arrayValue'].get('values',[])]
    return None
periods=get(B+"/daily_leaderboard?pageSize=100&showMissing=false")
docs=periods.get('documents',[])
print("PERIODS:",len(docs))
for d in docs:
    pid=d['name'].rsplit('/',1)[-1]
    f={k:dec(v) for k,v in d.get('fields',{}).items()}
    print("PERIOD",pid,json.dumps(f,ensure_ascii=False)[:200])
    try:
        us=get(B+"/daily_leaderboard/"+pid+"/users?pageSize=100&showMissing=false")
        rows=[]
        for u in us.get('documents',[]):
            uf={k:dec(v) for k,v in u.get('fields',{}).items()}
            rows.append((u['name'].rsplit('/',1)[-1],uf.get('count'),uf.get('name')))
        print("   USERS:",len(rows),json.dumps(rows,ensure_ascii=False)[:800])
    except Exception as e:
        print("   USERS_ERR",e)
PY
