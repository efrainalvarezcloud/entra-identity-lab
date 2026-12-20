<#
.SYNOPSIS
  Read-only export of Conditional Access policies, one JSON file per policy.

.DESCRIPTION
  - Raw policies (with IDs) go to raw\conditional-access\, which Git ignores.
  - Redacted copies go to policies\conditional-access\, safe to commit:
      group, user and role IDs are replaced with display names, and any
      other GUID (tenant, policy, authentication strength) becomes <ID>.
  - Uses delegated, read-only permissions. Nothing in the tenant changes.

.EXAMPLE
  .\scripts\Export-ConditionalAccess.ps1
#>

$ErrorActionPreference = 'Stop'
$root      = Split-Path -Parent $PSScriptRoot
$rawDir    = Join-Path $root 'raw\conditional-access'
$publicDir = Join-Path $root 'policies\conditional-access'
New-Item -ItemType Directory -Force -Path $rawDir, $publicDir | Out-Null

$scopes = @('Policy.Read.All', 'Group.Read.All', 'User.ReadBasic.All', 'RoleManagement.Read.Directory')
Connect-MgGraph -Scopes $scopes -NoWelcome

# Build an ID -> readable name map for everything a policy can reference.
$names = @{}
Get-MgGroup -All -Property 'id,displayName' | ForEach-Object { $names[$_.Id] = "group:$($_.DisplayName)" }
Get-MgUser -All -Property 'id,displayName' | ForEach-Object { $names[$_.Id] = "user:$($_.DisplayName)" }
Get-MgRoleManagementDirectoryRoleDefinition -All | ForEach-Object {
    $names[$_.Id] = "role:$($_.DisplayName)"
    if ($_.TemplateId) { $names[$_.TemplateId] = "role:$($_.DisplayName)" }
}

$guid = '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'
# -ErrorAction Stop on the call itself: Graph cmdlets can ignore the script-level setting,
# and an export that fails quietly looks like an export that worked.
$policies = Get-MgIdentityConditionalAccessPolicy -All -ErrorAction Stop
if (-not $policies) { throw 'No Conditional Access policies returned. Check that a reader role (Global Reader) is active, then run Disconnect-MgGraph and try again.' }

foreach ($p in $policies) {
    $safeName = ($p.DisplayName -replace '[^A-Za-z0-9\-_]', '_')
    $json = $p | ConvertTo-Json -Depth 20

    # Raw copy, ignored by Git.
    $json | Out-File (Join-Path $rawDir "$safeName.json") -Encoding utf8

    # Redacted copy: known IDs become names, any leftover GUID becomes <ID>.
    $redacted = [regex]::Replace($json, $guid, {
        param($m)
        # PowerShell hashtables ignore case, so this matches either casing.
        if ($names.ContainsKey($m.Value)) { return $names[$m.Value] }
        return '<ID>'
    })
    $redacted | Out-File (Join-Path $publicDir "$safeName.json") -Encoding utf8
    Write-Host "Exported $($p.DisplayName) [$($p.State)]" -ForegroundColor Green
}

Disconnect-MgGraph | Out-Null
Write-Host ''
Write-Host "Raw (ignored):  $rawDir" -ForegroundColor Cyan
Write-Host "Redacted:       $publicDir" -ForegroundColor Cyan
Write-Host 'Next: open one redacted file to check it, then run scripts\Check-Redaction.ps1.'
