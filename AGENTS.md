# opentofu-version-manifest-pipeline-test

Throwaway test repo: a stand-in cluster module (repo root) plus root configurations
in `live/` and `live-bump/` that exercise
[opentofu-module-version-manifest](https://github.com/GlueOps/opentofu-module-version-manifest)
through the GlueOps OpenTofu CD action.

## Repo map

- repo root, `modules/`: the stand-in module, tagged `v0.3.0` and `v0.4.0`.
- `live/`, `live-bump/`: root configurations pinned to those two tags.
- `.github/workflows/pipeline.yml`: runs the CD action and asserts on the record.

## Rules

- OpenTofu only; run it in Docker locally.
- Public repo: no real infrastructure, credentials or tenant data.

## Decisions

- State uses the local backend on the runner; it is deliberately not kept between
  workflow runs.
