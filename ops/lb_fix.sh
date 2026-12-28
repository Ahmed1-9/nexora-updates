#!/bin/bash
# One-shot: correct the two remaining Friday-week rows in daily_leaderboard/week_2026-W52/users.
# Runs inside Cloud Shell (service-account token from the metadata server bypasses Firestore rules).
set -u
T=$(curl -s -H "Metadata-Flavor: Google" http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/token | sed 's/.*"access_token":"\([^"]*\)".*/\1/')
if [ ${#T} -lt 20 ]; then echo "TOKEN FAILED len=${#T}"; exit 1; fi
echo "token len ${#T}"
PS=1798149600000
put () {
  uid=$1; cnt=$2
  echo "--- $uid -> count $cnt"
  curl -s -X PATCH \
    -H "Authorization: Bearer $T" -H "Content-Type: application/json" \
    "https://firestore.googleapis.com/v1/projects/nexora-cbe01/databases/(default)/documents/daily_leaderboard/week_2026-W52/users/$uid?updateMask.fieldPaths=count&updateMask.fieldPaths=periodStart" \
    -d "{\"fields\":{\"count\":{\"integerValue\":\"$cnt\"},\"periodStart\":{\"integerValue\":\"$PS\"}}}" \
    | python3 -c "import sys,json;d=json.load(sys.stdin);f=d.get('fields',{});print('ok',f.get('count',{}).get('integerValue'),f.get('periodStart',{}).get('integerValue')) if 'fields' in d else print('ERR',json.dumps(d)[:300])"
}
put X32yoD0QSBUZsjN58yh6geJ7bnk1 1
put ScL1K8s491eiNzcoWZAxkaM6FzB3 0
