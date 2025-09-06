function Register-Options {
    param (
        [hashtable]$cmdletArgs
    )

    if ($cmdletArgs['help']) {
        Show-HelpText
        exit
    }

    Show-AsciiArt
}

function Quit {
    $RunTime = New-TimeSpan -Start $global:StartTime -End (get-date) 
    Write-OK "Runtime : [$($RunTime.Hours):$($RunTime.Minutes):$($RunTime.Seconds).$($RunTime.Milliseconds)]"
    exit
}

function Show-AsciiArt {
    $header = @"
   __  _______ ____     ________              __            
  / / / / ___// __ )   / ____/ /_  ___  _____/ /_____  _____
 / / / /\__ \/ __  |  / /   / __ \/ _ \/ ___/ //_/ _ \/ ___/
/ /_/ /___/ / /_/ /  / /___/ / / /  __/ /__/ ,< /  __/ /    
\____//____/_____/   \____/_/ /_/\___/\___/_/|_|\___/_/     

⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⣷⣄⠀⠀⠀⠀⠀       
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⣿⣅⣹⣿⣷⣄⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⣷⣄⠈⠳⣄⠙⢿⣿⣿⣏⢙⣿⠗⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⣿⣿⣿⣿⣷⣄⠙⢷⣄⠙⢿⣿⠟⠁⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⠀⠀⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣷⣄⠙⠳⣄⠁⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠀⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣷⣄⡈⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠀⠀⠀⠀⠀⠀
⠀⠀⠀⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁⠀⠀⠀⠀⠀⠀⠀
⠀⢀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⢸⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠙⢿⣿⣿⣿⣿⣿⣿⣿⣿⣿⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠙⢿⣿⣿⣿⣿⣿⠟⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
⠀⠀⠀⠀⠀⠀⠉⠉⠉⠉⠁⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀⠀
"@
    Get-Funky $header
}

function Get-Funky {
    param([string]$Text)

    $rainbowColors = @(
        [System.ConsoleColor]::Red,
        [System.ConsoleColor]::Yellow,
        [System.ConsoleColor]::Green,
        [System.ConsoleColor]::Cyan,
        [System.ConsoleColor]::Blue,
        [System.ConsoleColor]::Magenta
    )

    $Text.ToCharArray() | ForEach-Object {
        switch -Regex ($_) {
            "`r" {
                break
            }
            "`n" {
                Write-Host ""
                break
            }
            "[^ ]" {
                $writeHostOptions = @{
                    ForegroundColor = $rainbowColors | get-random
                    NoNewLine       = $true
                }
                Write-Host $_ @writeHostOptions 
                break
            }
            " " {
                Write-Host " " -NoNewline
            }
        } 
    }
    Write-Host ""
}

function Write-Out([string]$msg, [string]$color) {
    Write-Host $msg -ForegroundColor $color
}

function Write-OK([string]$msg) {
    Write-Out "[ ✅ ] $msg" "Green"
}

function Write-Warn([string]$msg) {
    Write-Out "[ ⚠️ ] $msg" "Yellow"
}

function Write-Info([string]$msg) {
    Write-Out "[ ℹ️ ] $msg" "Blue"
}

function Write-Msg([string]$msg) {
    Write-Out "[ ✴️ ] $msg" "White"
}

function Write-Err([string]$msg) {
    Write-Out "[ ❌ ] $msg" "Red"
    exit
}

function Show-HelpText {
    Write-Msg "+----------------------------------------------------------------------------------------+"
    Write-Msg "| Usage: .\usb-checker.ps1 -option <argument>                                            |"
    Write-Msg "+-----------------------+----------------------------------------------------------------+"
    Write-Msg "| -drive <string>       | show only information about the USB device mounted at <string> |"
    Write-Msg "| -verbose              | print all details                                              |"
    Write-Msg "| -help                 | show this helptext and exit                                    |"
    Write-Msg "+-----------------------+----------------------------------------------------------------+"
    Write-Msg "| Examples                                                                               |"
    Write-Msg "| .\usb-checker.ps1 -drive E                                    (accepts both E: and E)  |"
    Write-Msg "| .\usb-checker.ps1 -help                                                                |"
    Write-Msg "| .\usb-checker.ps1 -verbose                                                             |"
    Write-Msg "+----------------------------------------------------------------------------------------+"
}

function Show-BLVolumeInfo {
    param (
        [object] $item
    )

    # make sure we have a proper array
    if (-not ($Data -is [System.Collections.IEnumerable])) {
        $Data = @($Data)
    }

    # Validate all required fields are populated
    $requiredFields = @("IsInit", "VolumeId", "Status", "Type")
    $allFieldsSet = $true

    foreach ($field in $requiredFields) {
        if (-not ($item.PSObject.Properties[$field]) -or $null -eq $item.$field -or $item.$field -eq "") {
            $allFieldsSet = $false
            break
        }
    }

    # Discard if missing Info
    if (-not $allFieldsSet) {
        return
    }

    Write-Info "--------------+"
    Write-Info "Bitlocker     |"
    Write-Info "--------------+"
    Write-Msg "Initialized   | $($item.IsInit)"
    Write-Msg "Volume ID     | $($item.VolumeId)"
    Write-Msg "Protection    | $($item.Status)"
    Write-Msg "Type          | $($item.Type)"
}

function Get-AccessToken {
    $body = @{
        grant_type    = "client_credentials"
        client_id     = $global:clientId
        client_secret = $global:clientSecret
        scope         = $global:scope
    }

    try {
        $tokenResponse = Invoke-RestMethod -Uri $rest_uri -Method POST -Body $body -ContentType "application/x-www-form-urlencoded"
        $accessToken = $tokenResponse.access_token
        Write-OK "Got Access Token             [ $($accessToken.Substring(0, 11))... ] "
    }
    catch {
        Write-Warn "Could not get Access Token for Graph API"
        Write-Warn "$($_.Exception.Message)"
        $global:skipIntune = $true
        return $null
    }


    return $accessToken
}

function Find-IntuneIndicator {
    param (
        [object]$drive
    )

    $indicators = $global:IntuneIndicators.settingInstance.groupSettingCollectionValue[0].children
    $targetSettingId = "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_instancepathid"
    $foundValues = @()

    foreach ($indicator in $indicators) {
        if ($indicator.groupSettingCollectionValue) {
            foreach ($group in $indicator.groupSettingCollectionValue) {
                if ($group.children) {
                    foreach ($child in $group.children) {
                        if ($child.settingDefinitionId -eq $targetSettingId) {
                            $value = $child.simpleSettingValue.value
                            $foundValues += $value
                        }
                    }
                }
            }
        }
    }

    return $foundValues -contains $drive.PNPDeviceID
}

function Get-EntryName {
    param (
        [string]$UsbName
    )
    $date = Get-Date -Format "yyyy-MM-dd"
    $pcName = $env:COMPUTERNAME
    $username = $env:USERNAME

    $fileName = "${date} [ ${pcName} ]-[ ${username} ]-[ ${UsbName} ]"
    
    return $fileName
}

function Get-NewSettingInstanceEntry {
    param (
        [string]$id,
        [string]$name
    )

    $name = Get-EntryName $name

    $si = @{
        "@odata.type"                 = "#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance"
        "settingDefinitionId"         = "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist"
        "groupSettingCollectionValue" = @(
            @{
                "children" = @(
                    @{
                        "@odata.type"         = "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance"
                        "settingDefinitionId" = "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_name"
                        "simpleSettingValue"  = @{
                            "@odata.type" = "#microsoft.graph.deviceManagementConfigurationStringSettingValue"
                            "value"       = "$($name)"
                        }
                    },
                    @{
                        "@odata.type"         = "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance"
                        "settingDefinitionId" = "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_instancepathid"
                        "simpleSettingValue"  = @{
                            "@odata.type" = "#microsoft.graph.deviceManagementConfigurationStringSettingValue"
                            "value"       = "$($id)"
                        }
                    }
                )
            }
        )
    }

    return $si
}

function Test-UserConsent {
    param (
        [PSCustomObject[]]$pool
    )

    if ($pool.Count -eq 0) {
        Write-Info "no new USB devices found"
        return $false
    }

    Write-Msg "+-----------------------------------------------+"
    Write-Msg "| This will add the USB devices below to Intune |"
    Write-Msg "| ASR policy and allow access to its files !    |"
    Write-Msg "+-----------------------------------------------+"

    foreach ($item in $pool) {
        Write-Info "[ $($item.LogicalName) ] - [ $($item.InstanceId) ]"
    }

    Write-Host ""

    $attemptCount = 0
    $maxAttempts = 3
    while ($attemptCount -lt $maxAttempts) {
        $i = Read-Host "Do you want to continue? (y/n)"
        switch ($i.ToLower()) {
            'y' {
                Write-Ok "You chose : 'Yes'"
                return $true
            }
            'n' {
                Write-Ok "You chose : 'No'"
                return $false
            }
            default {
                Write-Warn "Invalid input. Press 'y' or 'n'"
                $attemptCount++
                Write-Warn "Attempt [ $attemptCount | $maxAttempts ]"
            }
        }
    }
    Write-Info "Maximum attempts reached. Defaulting to 'No'"
    return $false
}