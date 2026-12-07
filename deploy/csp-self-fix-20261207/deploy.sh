#!/usr/bin/env bash
set -euo pipefail
P=happy-hour-landing-version-2; R=us-east4; S=barsys-happyhours-production
REPO=us-east4-docker.pkg.dev/$P/barsys-staging/app
TAG=csp-self-1207
cd "$(dirname "$0")"
traffic(){ gcloud run services describe $S --project $P --region $R --format=json \
  | python3 -c "import json,sys;t=json.load(sys.stdin)['status']['traffic'];print(next(x.get($1,'') for x in t if $2))"; }
PREV=$(traffic "'revisionName'" "x.get('percent')==100")
BASE=$(gcloud run revisions describe "$PREV" --project $P --region $R --format='value(status.imageDigest)')
echo "Live revision: $PREV"; echo "Live image:    $BASE"
cp ../apex-analytics-20261022/patch.mjs ./patch.mjs
cat > cloudbuild.yaml <<YAML
steps:
- name: gcr.io/cloud-builders/docker
  args: [build, --build-arg, BASE_IMAGE=$BASE, -t, $REPO:$TAG, .]
images: [$REPO:$TAG]
YAML
gcloud builds submit --project $P --region $R --config cloudbuild.yaml .
rm -f patch.mjs cloudbuild.yaml
gcloud run deploy $S --project $P --region $R --image $REPO:$TAG \
  --revision-suffix $TAG --no-traffic --tag csp-check
URL=$(traffic "'url'" "x.get('tag')=='csp-check'" || true)
echo; echo "Candidate URL: $URL"
echo "Go live:  gcloud run services update-traffic $S --project $P --region $R --to-revisions $S-$TAG=100"
echo "Rollback: gcloud run services update-traffic $S --project $P --region $R --to-revisions $PREV=100"
