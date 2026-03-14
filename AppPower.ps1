#Requires -Version 5.1
<#
.SYNOPSIS
    Point d'entrée de l'application AppPower.
.DESCRIPTION
    Lance l'application desktop Windows AppPower.
.EXAMPLE
    .\AppPower.ps1
#>

[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$scriptRoot = $PSScriptRoot
. "$scriptRoot\src\Main.ps1"
