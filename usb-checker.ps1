param(
    [switch] $help = $false,
    [switch] $verbose = $false,
    [string] $drive = ""
)

$global:StartTime = Get-Date 
$global:Verbose = $verbose
$global:runningAsAdmin = $false
$global:skipIntune = $false
$global:tenantId = ""          # your Tenant Id
$global:clientId = ""          # Azure App Reg.

$global:policyId = ""          # DevPolicy Id
$global:policyName = ""        # DevPolicy 
$global:policyDescription = "" # DevPolicy 

$global:clientSecret = ""      # Secret for App Reg.
$global:accessToken = ""       # retrieved via API
$global:scope = "https://graph.microsoft.com/.default"
$global:uri = "https://graph.microsoft.com/beta/deviceManagement/reusablePolicySettings/$($policyId)"
$global:rest_uri = "https://login.microsoftonline.com/$tenantId/oauth2/v2.0/token"

Try {
    Import-Module "$PSScriptRoot\functions.PSM1" -ErrorAction Stop -Force
    Import-Module "$PSScriptRoot\util.PSM1" -ErrorAction Stop -Force
    Register-Options $PSBoundParameters

    Write-OK "Successfully imported Module [ functions.PSM1 ]"   
    Write-OK "Successfully imported Module [ util.PSM1      ]"   
} Catch {
    $ErrorMessage = $_.Exception.Message
    $s = "[!] ---------------------------------"
    Write-Host $s -ForegroundColor Red
    Write-Host "[!] $ErrorMessage" -ForegroundColor Red
    Write-Host $s -ForegroundColor Red

    exit
}

$global:accessToken = Get-AccessToken
$global:IntuneIndicators = Get-IntuneSettingIndicators

# for BitLocker volumes
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin) {
    $global:runningAsAdmin = $true
    Write-OK "Powershell started with Admin Privileges, trying to get BitLocker information if available."
} else {
    Write-Warn "Powershell started without Admin Privileges, cannot collect BitLocker information."
}

# we only want to check a specific drive
if ($drive -ne "") {
    if ($drive -notlike "*:") {
        $dl = "$($drive):"
    } else {
        $dl = $drive
    }
    $data = Get-DriveInfo -DriveLetter $dl
} else {
    $data = Get-DriveInfo
}

if ($data.Count -eq 0) {
    Write-Warn "No USB storage devices found."
    Quit
}

# print the data
Show-DriveInfo $data

# set indicator in ASR ReusableSettings
Set-IntuneSettingIndicators $data

Quit
