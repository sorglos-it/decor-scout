<#
.SYNOPSIS
    Copies the Missing Decor Vendors add-on into the game's AddOns folder.
.DESCRIPTION
    Copies apps\desktop to <AddOns>\housing-vendors. The tests and the VERSION file stay behind.
    Running it again updates the add-on: files that no longer exist in the add-on are removed
    from that one folder, nothing else in AddOns is touched.
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\tools\install.ps1 -AddOns "C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$AddOns
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $AddOns -PathType Container)) {
    throw "AddOns folder not found: $AddOns"
}
$source = Join-Path $PSScriptRoot '..\apps\desktop'
$target = Join-Path $AddOns 'housing-vendors'

robocopy $source $target /MIR /XD tests /XF VERSION /NFL /NDL /NJH /NJS /NP | Out-Null
# robocopy reports success with 0 to 7, failure with 8 and above
if ($LASTEXITCODE -ge 8) {
    throw "robocopy failed with exit code $LASTEXITCODE"
}
Write-Host "Missing Decor Vendors installed to $target"
