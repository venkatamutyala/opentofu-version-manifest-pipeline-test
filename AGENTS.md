# opentofu-version-manifest-pipeline-test

Throwaway test repo: a stand-in cluster module (repo root) plus root configurations
in `live/` and `live-bump/` that exercise
[opentofu-module-version-manifest](https://github.com/GlueOps/opentofu-module-version-manifest)
through the GlueOps OpenTofu CD action.

## Repo map

- repo root, `modules/`: the stand-in module, tagged `v0.3.0` and `v0.4.0`.
- `live/`, `live-bump/`: root configurations for the single-module stand-in.
- `modules/tenant-base`, `modules/captain-cluster` and their versioned siblings: a
  stand-in for a repo that ships several modules, tagged `v0.5.0` and `v0.6.0`.
- `live-multy/`, `live-multy-bump/`: root configurations for those.
- `.github/workflows/pipeline.yml`: runs the CD action and asserts on the record.

## Rules

- OpenTofu only; run it in Docker locally.
- Public repo: no real infrastructure, credentials or tenant data.

## Decisions

- State uses the local backend on the runner; it is deliberately not kept between
  workflow runs.
