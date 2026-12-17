<#
.SYNOPSIS
  Scans the files Git tracks for things that must not be published: GUIDs (tenant, object
  and app IDs), .onmicrosoft.com domains, email addresses, and common secret
  patterns. Run it before every push. Exit code 1 means something was found.

.EXAMPLE
  .\scripts\Check-Redaction.ps1
#>

$root = Split-Path -Parent $PSScriptRoot

$patterns = [ordered]@{
    'GUID (tenant, object or app ID)' = '\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b'
    'onmicrosoft.com domain'          = '[A-Za-z0-9-]+\.onmicrosoft\.com'
    'Email address'                   = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
    'Client secret or password'       = '(?i)(client_?secret|password|pwd)\s*[:=]\s*\S+'
    'Private key block'               = '-----BEGIN [A-Z ]*PRIVATE KEY-----'
    'Bearer token'                    = '(?i)bearer\s+[A-Za-z0-9\-_\.]{20,}'
    'Certificate thumbprint'          = '(?i)thumbprint\W{0,5}[0-9a-f]{40}\b'
}

# Placeholders that are allowed
$allowed = '<TENANT_ID>|<OBJECT_ID>|<APP_ID>|contoso-lab|example\.com'

# Scan only files Git tracks. Ignored files (raw\, *.csv, secrets) never leave
# this PC, so flagging them would only be noise.
$tracked = git -C $root ls-files
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Could not list tracked files. Is this a Git repository?' -ForegroundColor Red
    exit 1
}
$files = $tracked |
    Where-Object { $_ -notmatch '(^|/)Check-Redaction\.ps1$' } |
    ForEach-Object { Get-Item -LiteralPath (Join-Path $root $_) -ErrorAction SilentlyContinue } |
    Where-Object { $_ }

$found = 0
foreach ($file in $files) {
    $lineNumber = 0
    foreach ($line in Get-Content -LiteralPath $file.FullName -ErrorAction SilentlyContinue) {
        $lineNumber++
        if ($line -match $allowed) { continue }
        foreach ($name in $patterns.Keys) {
            if ($line -match $patterns[$name]) {
                $relative = $file.FullName.Substring($root.Length + 1)
                Write-Host ("[{0}] {1}:{2}" -f $name, $relative, $lineNumber) -ForegroundColor Yellow
                $found++
            }
        }
    }
}

if ($found -gt 0) {
    Write-Host "`n$found item(s) to redact. Do not push yet." -ForegroundColor Red
    exit 1
}

Write-Host 'Clean: nothing to redact.' -ForegroundColor Green
exit 0
