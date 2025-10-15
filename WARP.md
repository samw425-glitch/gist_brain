# WARP.md

This file provides guidance to WARP (warp.dev) when working with code in this repository.

## Common commands

- Scaffold a new thought cell (run from repo root):

```powershell path=null start=null
scripts/New-Gist.ps1 -Title "First Thought" -Intent "Seed the Alien Brain" -Priority high -Status new
```

- Create a child/iteration linked to a parent gist (use an ID or identifier you track):

```powershell path=null start=null
scripts/New-Gist.ps1 -Title "Follow-up Thought" -Intent "Iterate" -ParentGist abcdef12 -Status processing
```

- Validate all gist metadata:

```powershell path=null start=null
scripts/Test-GistMetadata.ps1
```

- Validate a single gist file:

```powershell path=null start=null
scripts/Test-GistMetadata.ps1 -Path gists/2025-01/my-thought-1234abcd.md
```

Outputs are written to `gists/YYYY-MM/<slug>-<id>.md` with YAML metadata and a JSON payload skeleton.

Notes:
- Requires Windows PowerShell (pwsh). No external dependencies.
- This repo defines no build system, test suite, or lint configuration.

## Conventions: slugs & linking

- Slugs (from `scripts/New-Gist.ps1`):
  - lowercase; remove non-alphanumerics except spaces and dashes;
  - whitespace -> single `-`; collapse repeated `-`; trim leading/trailing `-`.
- File naming: `gists/YYYY-MM/<slug>-<id>.md` where `<id>` is the first 8 chars of a GUID.
- Parent pointer in YAML: `parent_gist` is `null` when omitted; otherwise it is a quoted string.
- Link tracking in body (keep IDs short and human-readable):

```markdown path=null start=null
## Links
- parent: 1234abcd
- children:
  - 5678ef90
  - 1122aabb
```

## Architecture overview

- docs/protocol.md — Operational protocol for GistGhost
  - Defines the system behavior: each Gist is a “thought cell” with required metadata; statuses: `new | processing | complete | evolving`.
  - Workflow: when a thought is marked `complete`, spawn a new iteration and link parent/child rather than overwriting.

- schema/gist-metadata.schema.json — Contract for metadata
  - Required fields: `origin_hydra, intent, priority, timestamp, version, status`.
  - Enumerations: `priority` in `low|normal|high|critical`; `status` in `new|processing|complete|evolving`.

- scripts/New-Gist.ps1 — Thought-cell scaffolder
  - Parameters: `Title*`, `Intent*`, `Priority (low|normal|high|critical)`, `Status (new|processing|complete|evolving)`, `ParentGist?`, `OriginHydra (default: GistGhost)`, `Version (default: v0.1.0)`.
  - Behavior: slugifies title, generates an 8-char GUID, writes YAML front-matter + Markdown skeleton with an embedded JSON payload block, and organizes files by month (`gists/YYYY-MM`).

- gists/ — Output store for generated thought cells (monthly folders). A `.gitkeep` ensures the dir is tracked.

## Validation

- `scripts/Test-GistMetadata.ps1` performs lightweight checks aligned with `schema/gist-metadata.schema.json` and exits non-zero on failures.
