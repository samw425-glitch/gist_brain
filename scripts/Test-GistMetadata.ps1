param(
  [string[]]$Path
)

if (-not $Path -or $Path.Count -eq 0) {
  if (Test-Path -Path 'gists') {
    $Path = Get-ChildItem -Path 'gists' -Recurse -File -Filter '*.md' | Select-Object -ExpandProperty FullName
  } else {
    Write-Host "No 'gists' directory found and no -Path provided." -ForegroundColor Yellow
    exit 0
  }
}

$failed = 0

function Get-FrontMatter {
  param([string]$FilePath)
  $lines = Get-Content -Path $FilePath -Encoding UTF8
  if (-not $lines) { return $null }

  $start = -1; $end = -1
  for ($i = 0; $i -lt $lines.Length; $i++) {
    if ($lines[$i].Trim() -eq '---') { $start = $i; break }
  }
  if ($start -ge 0) {
    for ($j = $start + 1; $j -lt $lines.Length; $j++) {
      if ($lines[$j].Trim() -eq '---') { $end = $j; break }
    }
  }
  if ($start -lt 0 -or $end -lt 0 -or $end -le $start) { return $null }

  $fm = @{}
  for ($k = $start + 1; $k -lt $end; $k++) {
    $line = $lines[$k]
    if ([string]::IsNullOrWhiteSpace($line)) { continue }
    $trim = $line.Trim()
    if ($trim.StartsWith('#')) { continue }
    if ($line -match '^\s*([A-Za-z0-9_]+)\s*:\s*(.*)\s*$') {
      $key = $Matches[1]
      $val = $Matches[2].Trim()
      if ($val -eq 'null' -or $val -eq '~' -or $val -eq '') { $val = $null }
      elseif ((($val.StartsWith('"')) -and $val.EndsWith('"')) -or (($val.StartsWith("'")) -and $val.EndsWith("'"))) {
        $val = $val.Substring(1, $val.Length - 2)
      }
      $fm[$key] = $val
    }
  }
  return $fm
}

function Test-Metadata {
  param([hashtable]$Meta)
  $errors = @()

  if (-not $Meta.ContainsKey('origin_hydra') -or [string]::IsNullOrWhiteSpace($Meta['origin_hydra'])) { $errors += 'origin_hydra missing or empty' }
  if (-not $Meta.ContainsKey('intent') -or [string]::IsNullOrWhiteSpace($Meta['intent'])) { $errors += 'intent missing or empty' }

  $validPriorities = @('low','normal','high','critical')
  if (-not $Meta.ContainsKey('priority') -or -not ($validPriorities -contains $Meta['priority'])) { $errors += 'priority must be one of low|normal|high|critical' }

  $ts = $Meta['timestamp']
  if (-not $Meta.ContainsKey('timestamp') -or -not ($ts -match '^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d+)?Z$')) { $errors += 'timestamp must be ISO 8601 UTC (e.g. 2024-01-02T03:04:05.1234567Z)' }

  $ver = $Meta['version']
  if (-not $Meta.ContainsKey('version') -or -not ($ver -match '^v?\d+\.\d+\.\d+$')) { $errors += 'version must match ^v?\\d+\\.\\d+\\.\\d+$' }

  $validStatuses = @('new','processing','complete','evolving')
  if (-not $Meta.ContainsKey('status') -or -not ($validStatuses -contains $Meta['status'])) { $errors += 'status must be one of new|processing|complete|evolving' }

  if ($Meta.ContainsKey('parent_gist')) {
    $pg = $Meta['parent_gist']
    if ($pg -ne $null -and [string]::IsNullOrWhiteSpace($pg)) { $errors += 'parent_gist must be null or non-empty string' }
  }

  return ,$errors
}

foreach ($f in $Path) {
  try {
    $meta = Get-FrontMatter -FilePath $f
    if ($null -eq $meta) {
      Write-Host ("FAIL  {0}" -f $f) -ForegroundColor Red
      Write-Host " - missing YAML front matter block delimited by ---" -ForegroundColor Red
      $failed++
      continue
    }

    $errs = Test-Metadata -Meta $meta
    if ($errs.Count -gt 0) {
      Write-Host ("FAIL  {0}" -f $f) -ForegroundColor Red
      foreach ($e in $errs) { Write-Host (" - {0}" -f $e) -ForegroundColor Red }
      $failed++
    } else {
      Write-Host ("OK    {0}" -f $f) -ForegroundColor Green
    }
  } catch {
    Write-Host ("FAIL  {0}" -f $f) -ForegroundColor Red
    Write-Host (" - exception: {0}" -f $_.Exception.Message) -ForegroundColor Red
    $failed++
  }
}

if ($failed -gt 0) { exit 1 } else { exit 0 }
