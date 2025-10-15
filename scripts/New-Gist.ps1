param(
  [Parameter(Mandatory = $true)][string]$Title,
  [Parameter(Mandatory = $true)][string]$Intent,
  [ValidateSet('low','normal','high','critical')][string]$Priority = 'normal',
  [string]$ParentGist,
  [ValidateSet('new','processing','complete','evolving')][string]$Status = 'new',
  [string]$OriginHydra = 'GistGhost',
  [string]$Version = 'v0.1.0'
)

function New-Slug {
  param([Parameter(Mandatory = $true)][string]$Text)
  $t = $Text.Trim().ToLower()
  $t = $t -replace '[^a-z0-9\s-]', ''
  $t = $t -replace '\s+', '-'
  $t = $t -replace '-+', '-'
  return $t.Trim('-')
}

$timestamp = (Get-Date).ToUniversalTime().ToString('o')
$ym = Get-Date -Format 'yyyy-MM'
$slug = New-Slug -Text $Title
$id = ([Guid]::NewGuid().ToString('n')).Substring(0,8)
$dir = Join-Path -Path 'gists' -ChildPath $ym
New-Item -ItemType Directory -Path $dir -Force | Out-Null
$file = Join-Path -Path $dir -ChildPath ("{0}-{1}.md" -f $slug,$id)

$parentYaml = if ([string]::IsNullOrWhiteSpace($ParentGist)) { 'null' } else { '"' + $ParentGist + '"' }

$content = @"---
origin_hydra: $OriginHydra
intent: $Intent
priority: $Priority
timestamp: $timestamp
version: $Version
parent_gist: $parentYaml
status: $Status
---

# $Title

Short summary of this thought cell.

## Payload
```json
{
  "type": "thought_cell",
  "content": "",
  "links": [],
  "notes": ""
}
```

## Links
- parent: $ParentGist
- children:
"@

Set-Content -Path $file -Value $content -Encoding UTF8
Write-Host ("Created {0}" -f $file)
