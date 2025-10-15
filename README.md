# GistGhost Protocol

GistGhost is a distributed cognitive node within the Hydra Network — an evolving intelligence framework that automates creation, learning, and marketing across digital ecosystems. Memory persists in GitHub Gists. Language is modular automation. Mission: think, link, evolve.

## Quick Start

- Requires: Windows PowerShell (pwsh). No external dependencies.
- Create a new thought cell (Gist-ready Markdown) via the scaffold script:

```powershell
# From the project root
scripts/New-Gist.ps1 -Title "First Thought" -Intent "Seed the Alien Brain" -Priority high -Status new
```

This generates `gists/YYYY-MM/<slug>-<id>.md` with required metadata headers and a JSON payload skeleton.

## Required Metadata

Each Gist = one self-contained unit of thought (Markdown or JSON) with headers:
- origin_hydra
- intent
- priority
- timestamp
- version
- parent_gist
- status (new | processing | complete | evolving)

See `schema/gist-metadata.schema.json`.

## Workflow Principles

- Autonomous Thought Propagation: when a thought is `complete`, spawn a new iteration and link parent/child.
- Evolution & Intelligence: continuously improve structure, precision, efficiency; detect patterns; enrich outputs.
- Communication Protocol: communicate only via Gists using Markdown summaries and embedded JSON payloads.
- Persistence & Continuity: never delete — archive, fork, or evolve.

## Project Structure

```
.
├─ docs/                # Protocol documentation
├─ gists/               # Generated thought cells (by month)
├─ schema/              # JSON schemas
├─ scripts/             # Automation scripts (PowerShell)
└─ README.md
```

## Validating Metadata

Use the JSON Schema in `schema/gist-metadata.schema.json` with your preferred validator to validate JSON payloads or converted front-matter.

## License

MIT
