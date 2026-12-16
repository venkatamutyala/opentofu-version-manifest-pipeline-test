#!/usr/bin/env bash
# Asserts on the version-manifest record in the applied state.
#   check-record.sh <module tag> <changes on the first plan> <changes on the plan after apply>
set -euo pipefail

tag=$1 first_changes=$2 replan_changes=$3

state=$(sudo find "$RUNNER_TEMP" -path '*tfstate/terraform.tfstate' | head -1)
[ -n "$state" ] || { echo "::error::state file not found"; exit 1; }

record=$(sudo jq '[ .resources[]
      | select(.mode=="managed" and .type=="terraform_data")
      | .instances[]
      | (.attributes.input.value? | strings | try fromjson catch empty | objects)
      | select(.producer? == "GlueOps/opentofu-module-version-manifest") ]
    | if length == 0 then error("no version-manifest record in this state") else .[0] end' "$state")

{
  echo "### Record with the module at $tag"
  echo '```json'
  echo "$record"
  echo '```'
} >> "$GITHUB_STEP_SUMMARY"

expected_commit=$(git ls-remote "https://github.com/$GITHUB_REPOSITORY" "refs/tags/$tag" | cut -f1)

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
check "captain.source_type" "$(q .modules.captain.source_type)" git
check "captain.declared_ref" "$(q .modules.captain.declared_ref)" "$tag"
check "captain.ref_type" "$(q .modules.captain.ref_type)" tag
check "captain.resolved_commit" "$(q .modules.captain.resolved_commit)" "$expected_commit"
check "version_manifest.declared_ref" "$(q .modules.version_manifest.declared_ref)" v0.1.0
check "captain.node_pool.source_type" "$(q '.modules["captain.node_pool"].source_type')" local
check "captain.node_pool.cloud_init.declared_ref" "$(q '.modules["captain.node_pool.cloud_init"].declared_ref')" 0.24.1
check "captain.cluster_metadata.resolved_commit" "$(q '.modules["captain.cluster_metadata"].resolved_commit')" 488ab91e34a24a86957e397d9f7262ec5925586a
check "module entries" "$(q '.modules | keys | join(",")')" "captain,captain.bastion_cloud_init,captain.cluster_metadata,captain.node_pool,captain.node_pool.cloud_init,captain.node_pool.waggle,captain.waggle,version_manifest"
check "random provider version" "$(q '.providers["registry.opentofu.org/hashicorp/random"].version')" 3.6.3
check "null provider version" "$(q '.providers["registry.opentofu.org/hashicorp/null"].version')" 3.2.4
check "autoglue provider version" "$(q '.providers["registry.terraform.io/glueops/autoglue"].version')" 0.10.12
check "no unknown commit" "$(q '[.modules[] | select(.resolved_commit == "unknown")] | length')" 0

exit $fail
