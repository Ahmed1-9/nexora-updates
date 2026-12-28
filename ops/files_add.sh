#!/bin/bash
set -u
TOK=$(curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed -n 's/.*"access_token": *"\([^"]*\)".*/\1/p')
if [ -z "$TOK" ]; then echo "NO_TOKEN"; exit 1; fi
TOKEN="$TOK" python3 - <<'PY'
import json,os,urllib.request,urllib.error
TOK=os.environ['TOKEN']
BASE="https://firestore.googleapis.com/v1/projects/nexora-cbe01/databases/(default)/documents/app_config/files"
def call(url,method='GET',body=None):
    data=json.dumps(body).encode() if body is not None else None
    r=urllib.request.Request(url,data=data,method=method,
        headers={'Authorization':'Bearer '+TOK,'Content-Type':'application/json'})
    try:
        return json.loads(urllib.request.urlopen(r,timeout=90).read().decode())
    except urllib.error.HTTPError as e:
        body=e.read().decode()[:800]
        if e.code==404 and method=='GET':
            print('doc absent -> creating'); return {}
        print('HTTP',e.code,body); raise SystemExit(1)
def dec(v):
    if 'stringValue' in v: return v['stringValue']
    if 'integerValue' in v: return int(v['integerValue'])
    if 'doubleValue' in v: return v['doubleValue']
    if 'booleanValue' in v: return v['booleanValue']
    if 'timestampValue' in v: return v['timestampValue']
    if 'nullValue' in v: return None
    if 'mapValue' in v: return {k:dec(x) for k,x in v['mapValue'].get('fields',{}).items()}
    if 'arrayValue' in v: return [dec(x) for x in v['arrayValue'].get('values',[])]
    return None
def enc(x):
    if isinstance(x,bool): return {'booleanValue':x}
    if isinstance(x,str): return {'stringValue':x}
    if isinstance(x,int): return {'integerValue':str(x)}
    if isinstance(x,float): return {'doubleValue':x}
    if isinstance(x,list): return {'arrayValue':{'values':[enc(i) for i in x]}}
    if isinstance(x,dict): return {'mapValue':{'fields':{k:enc(v) for k,v in x.items()}}}
    return {'nullValue':None}
doc=call(BASE)
items=[dec(v) for v in doc.get('fields',{}).get('list',{}).get('arrayValue',{}).get('values',[])]
print('before:',[str(i.get('id')) for i in items])
new={
 'id':'nhb-biochem-complete-master-guide',
 'title':'مذكرة أسئلة ريتن بايو الكاملة — NHB',
 'subtitle':'كل أسئلة البايو المكتوبة بشرح عربي ومراجعة سريعة + اختبار',
 'subject':'biochemistry',
 'mode':'النظري',
 'meta':'PDF · 55 صفحة',
 'url':'https://github.com/Ahmed1-9/nexora-updates/releases/download/files/NHB-Biochemistry-Complete-Master-Guide.pdf',
 'fileName':'NEXORA-NHB-Biochemistry-Complete-Master-Guide.pdf',
 'art':'book'}
items=[i for i in items if str(i.get('id','')).lower()!=new['id']]+[new]
res=call(BASE+'?updateMask.fieldPaths=list','PATCH',{'fields':{'list':enc(items)}})
after=[dec(v) for v in res.get('fields',{}).get('list',{}).get('arrayValue',{}).get('values',[])]
print('after :',[str(i.get('id')) for i in after])
for i in after:
    if str(i.get('id'))==new['id']: print('ENTRY_OK', json.dumps(i,ensure_ascii=False))
PY
