<#
.SYNOPSIS
  Exports PIM settings for every Microsoft Entra role that has an eligible or active assignment.

.DESCRIPTION
  Phase 6 (configuration as code). For each role in use, reads the PIM role settings
  (activation duration, MFA, justification, approval and approvers, assignment expiry)
  and who holds the role (eligible or active, and until when).

  Writes:
    raw\pim\                    full Graph responses, with IDs (gitignored, never pushed)
    policies\pim\<Role>.json    redacted copy: IDs replaced with names or <ID>
    docs\evidence\pim-role-settings.md   readable summary table

  Read-only. Delegated sign-in as the lab admin. Needs an active role that can read PIM
  settings: Global Reader is the least-privileged choice.

  Scopes, both already consented for earlier scripts:
    RoleManagement.Read.Directory  role definitions, PIM schedules and PIM policies
    User.ReadBasic.All             turn user IDs into display names

  Docs:
    https://learn.microsoft.com/powershell/microsoftgraph/how-to-manage-pim-policies
    https://learn.microsoft.com/graph/api/policyroot-list-rolemanagementpolicyassignments
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root      = Split-Path -Parent $PSScriptRoot
$rawDir    = Join-Path $root 'raw\pim'
$outDir    = Join-Path $root 'policies\pim'
$summary   = Join-Path $root 'docs\evidence\pim-role-settings.md'
$guidRegex = '[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}'

foreach ($d in $rawDir, $outDir) { if (-not (Test-Path $d)) { New-Item -ItemType Directory -Path $d | Out-Null } }

Connect-MgGraph -Scopes 'RoleManagement.Read.Directory', 'User.ReadBasic.All' -NoWelcome

# GET that follows paging and returns every item.
function Get-GraphAll([string]$Uri) {
    $items = @()
    while ($Uri) {
        $page   = Invoke-MgGraphRequest -Method GET -Uri $Uri
        $items += $page.value
        $Uri    = $page.'@odata.nextLink'
    }
    return $items
}

try {
    $roleDefs    = Get-GraphAll 'v1.0/roleManagement/directory/roleDefinitions?$select=id,displayName'
    $eligible    = Get-GraphAll 'v1.0/roleManagement/directory/roleEligibilitySchedules'
    $activeNow   = Get-GraphAll 'v1.0/roleManagement/directory/roleAssignmentScheduleInstances'
} catch {
    Write-Host "Graph refused the read. Activate a role that can read PIM (Global Reader is enough), then sign in again." -ForegroundColor Red
    throw
}

# ID -> readable name, used for the summary and for redaction.
$names = @{}
foreach ($r in $roleDefs) { $names[$r.id.ToLower()] = "role:$($r.displayName)" }

function Resolve-Name([string]$Id) {
    if (-not $Id) { return '' }
    $key = $Id.ToLower()
    if (-not $names.ContainsKey($key)) {
        try {
            $u = Invoke-MgGraphRequest -Method GET -Uri "v1.0/users/$Id`?`$select=displayName"
            $names[$key] = "user:$($u.displayName)"
        } catch {
            $names[$key] = '<ID>'   # group or other object this script isn't allowed to read
        }
    }
    return $names[$key]
}

function Get-Rule($Rules, [string]$Id) { $Rules | Where-Object { $_.id -eq $Id } | Select-Object -First 1 }

function Format-End($Expiration) {
    if (-not $Expiration -or $Expiration.type -eq 'noExpiration') { return 'Permanent' }
    if ($Expiration.endDateTime) { return ([datetime]$Expiration.endDateTime).ToString('yyyy-MM-dd') }
    return $Expiration.type
}

$roleIds = @($eligible.roleDefinitionId) + @($activeNow.roleDefinitionId) | Where-Object { $_ } | Sort-Object -Unique
$rows = @()

foreach ($roleId in $roleIds) {
    $roleName = (Resolve-Name $roleId) -replace '^role:', ''
    $filter   = [uri]::EscapeDataString("scopeId eq '/' and scopeType eq 'DirectoryRole' and roleDefinitionId eq '$roleId'")
    $uri      = 'v1.0/policies/roleManagementPolicyAssignments?$filter=' + $filter + '&$expand=policy($expand=rules)'
    $assign   = (Invoke-MgGraphRequest -Method GET -Uri $uri).value | Select-Object -First 1
    $rules    = $assign.policy.rules

    $activation = Get-Rule $rules 'Expiration_EndUser_Assignment'
    $enable     = Get-Rule $rules 'Enablement_EndUser_Assignment'
    $approval   = Get-Rule $rules 'Approval_EndUser_Assignment'
    $eligExp    = Get-Rule $rules 'Expiration_Admin_Eligibility'
    $activeExp  = Get-Rule $rules 'Expiration_Admin_Assignment'

    $approvers = @()
    if ($approval.setting.isApprovalRequired) {
        foreach ($stage in $approval.setting.approvalStages) {
            foreach ($a in $stage.primaryApprovers) {
                $id = if ($a.userId) { $a.userId } else { $a.groupId }
                $n  = Resolve-Name $id
                if ($n -ne '<ID>')        { $approvers += ($n -replace '^user:', '') }
                elseif ($a.description)  { $approvers += $a.description }
                else                     { $approvers += '<ID>' }
            }
        }
    }

    $eligibleHolders = $eligible | Where-Object { $_.roleDefinitionId -eq $roleId } | ForEach-Object {
        '{0} (until {1})' -f ((Resolve-Name $_.principalId) -replace '^user:', ''), (Format-End $_.scheduleInfo.expiration)
    }
    $activeHolders = $activeNow | Where-Object { $_.roleDefinitionId -eq $roleId } | ForEach-Object {
        $end  = if ($_.endDateTime) { ([datetime]$_.endDateTime).ToString('yyyy-MM-dd HH:mm') } else { 'Permanent' }
        $kind = if ($_.assignmentType -eq 'Activated') { 'PIM activated' } else { 'assigned' }
        '{0} ({1}, {2})' -f ((Resolve-Name $_.principalId) -replace '^user:', ''), $kind, $end
    }

    $approvalText = 'No'
    if ($approval.setting.isApprovalRequired) { $approvalText = 'Yes: ' + ($approvers -join ', ') }
    $eligibleMax = 'Permanent allowed'
    if ($eligExp.isExpirationRequired) { $eligibleMax = $eligExp.maximumDuration }
    $activeMax = 'Permanent allowed'
    if ($activeExp.isExpirationRequired) { $activeMax = $activeExp.maximumDuration }

    $rows += [pscustomobject]@{
        Role          = $roleName
        Eligible      = ($eligibleHolders -join '; ')
        Active        = ($activeHolders -join '; ')
        MaxActivation = $activation.maximumDuration
        OnActivation  = (@($enable.enabledRules) -join ', ')
        Approval      = $approvalText
        EligibleMax   = $eligibleMax
        ActiveMax     = $activeMax
    }

    $safeName = $roleName -replace '[^A-Za-z0-9 -]', '' -replace ' ', '-'
    $json     = $assign | ConvertTo-Json -Depth 20
    Set-Content -Path (Join-Path $rawDir "$safeName.json") -Value $json -Encoding UTF8

    # Redact: known IDs become names, anything else becomes <ID>.
    $redacted = [regex]::Replace($json, $guidRegex, {
        param($m)
        $k = $m.Value.ToLower()
        if ($names.ContainsKey($k) -and $names[$k] -ne '<ID>') { $names[$k] } else { '<ID>' }
    })
    Set-Content -Path (Join-Path $outDir "$safeName.json") -Value $redacted -Encoding UTF8
    Write-Host "Exported PIM settings: $roleName"
}

# Readable summary
$md  = @("# PIM role settings (exported $(Get-Date -Format 'yyyy-MM-dd'))", '',
         'Generated by `scripts/Export-PimSettings.ps1`. Only roles with an eligible or active assignment are listed.',
         'Durations use ISO 8601: PT2H = 2 hours, P365D = 365 days.', '',
         '| Role | Eligible | Active now | Max activation | Required on activation | Approval | Max eligible assignment | Max active assignment |',
         '| --- | --- | --- | --- | --- | --- | --- | --- |')
foreach ($r in $rows) {
    $md += "| $($r.Role) | $($r.Eligible) | $($r.Active) | $($r.MaxActivation) | $($r.OnActivation) | $($r.Approval) | $($r.EligibleMax) | $($r.ActiveMax) |"
}
Set-Content -Path $summary -Value ($md -join "`n") -Encoding UTF8

$rows | Format-Table Role, MaxActivation, OnActivation, Approval -AutoSize
Write-Host ''
Write-Host "Raw (ignored):  $rawDir"
Write-Host "Redacted:       $outDir"
Write-Host "Summary:        $summary"
Write-Host 'Next: check the summary against decisions 0010 and 0011, then run scripts\Check-Redaction.ps1.'
