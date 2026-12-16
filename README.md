# opentofu-version-manifest-pipeline-test

A throwaway test repo. The repo root is a stand-in for a cluster module such as
GlueKube-Proxmox: a root module that builds node pools from a local submodule with
`for_each`, and pulls further modules from git tags. It creates no infrastructure
(only `random` and `null` resources).

`live/` and `live-bump/` are root configurations that call this module at `v0.3.0`
and `v0.4.0` together with
[opentofu-module-version-manifest](https://github.com/GlueOps/opentofu-module-version-manifest).
The workflow runs them through the GlueOps OpenTofu CD action and checks the record.
