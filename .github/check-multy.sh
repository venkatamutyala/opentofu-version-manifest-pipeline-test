#!/usr/bin/env bash
# Asserts on the version-manifest record for the multi-module roots.
#   check-multy.sh <module tag> <changes on the first plan> <changes on the plan after apply>
set -euo pipefail

tag=$1 first_changes=$2 replan_changes=$3
branch=feat/multy-change

state=$(sudo find "$RUNNER_TEMP" -path '*tfstate-multy/terraform.tfstate' | head -1)
[ -n "$state" ] || { echo "::error::state file not found"; exit 1; }

record=$(sudo jq '[ .resources[]
      | select(.mode=="managed" and .type=="terraform_data")
      | .instances[]
      | (.attributes.input.value? | strings | try fromjson catch empty | objects)
      | select(.producer? == "GlueOps/opentofu-module-version-manifest") ]
    | if length == 0 then error("no version-manifest record in this state") else .[0] end' "$state")

{
  echo "### Record with the modules at $tag"
  echo '```json'
  echo "$record"
  echo '```'
} >> "$GITHUB_STEP_SUMMARY"

repo="https://github.com/$GITHUB_REPOSITORY"
tag_commit=$(git ls-remote "$repo" "refs/tags/$tag" | cut -f1)
branch_commit=$(git ls-remote "$repo" "refs/heads/$branch" | cut -f1)

fail=0
check() {
  if [ "$2" = "$3" ]; then
    echo "ok    $1 = $2"
  else
    echo "::error::$1: expected '$3', got '$2'"
    fail=1
  fi
}

q() { jq -r "$1" <<<"$record"; }

check "first plan reports changes" "$first_changes" true
check "plan after apply reports changes" "$replan_changes" false
check "schema.major" "$(q .schema.major)" 2

for m in tenant_base cluster_nonprod cluster_prod; do
  check "$m.declared_ref" "$(q ".modules.$m.declared_ref")" "$tag"
  check "$m.ref_type" "$(q ".modules.$m.ref_type")" tag
  check "$m.resolved_commit" "$(q ".modules.$m.resolved_commit")" "$tag_commit"
done
check "tenant_base.subdir" "$(q .modules.tenant_base.subdir)" modules/tenant-base
check "cluster_prod.subdir" "$(q .modules.cluster_prod.subdir)" modules/captain-cluster

check "cluster_branch.declared_ref" "$(q .modules.cluster_branch.declared_ref)" "$branch"
check "cluster_branch.ref_type" "$(q .modules.cluster_branch.ref_type)" branch
check "cluster_branch.resolved_commit" "$(q .modules.cluster_branch.resolved_commit)" "$branch_commit"

check "tenant_base.primary_s3.source" "$(q '.modules["tenant_base.primary_s3"].source')" ../multy-s3-bucket/0.2.0
check "tenant_base.primary_s3.source_type" "$(q '.modules["tenant_base.primary_s3"].source_type')" local
check "cluster_prod.loki_s3.source" "$(q '.modules["cluster_prod.loki_s3"].source')" ../multy-s3-bucket/0.1.0
check "cluster_prod.argocd_helm_values.declared_ref" "$(q '.modules["cluster_prod.argocd_helm_values"].declared_ref')" 0.24.1
check "cluster_prod.argocd_helm_values.resolved_commit" "$(q '.modules["cluster_prod.argocd_helm_values"].resolved_commit')" dc699992922b452ccc521c3dfe9c9c5c1f8376af
check "tenant_base.dnssec_key.resolved_commit" "$(q '.modules["tenant_base.dnssec_key"].resolved_commit')" 488ab91e34a24a86957e397d9f7262ec5925586a

check "module entries" "$(q '.modules | length')" 17
check "modules with an unknown commit" "$(q '[.modules | to_entries[] | select(.value.resolved_commit == "unknown") | .key] | join(",")')" ""
check "modules with an unknown ref_type" "$(q '[.modules | to_entries[] | select(.value.ref_type == "unknown") | .key] | join(",")')" ""
check "random provider version" "$(q '.providers["registry.opentofu.org/hashicorp/random"].version')" 3.6.3
check "null provider version" "$(q '.providers["registry.opentofu.org/hashicorp/null"].version')" 3.2.4

exit $fail
