function Get-DriveInfo {
    param (
        [string] $DriveLetter
    )

    if ($DriveLetter) {
        Write-OK "Checking or Device with Drive Letter [ $DriveLetter ]"
    }
    else {
        Write-OK "Checking all connected USB storage devices"
    }

    # Get all USB disk drives, partitions, and logical disks
    $usbDrives = Get-WmiObject -Class Win32_DiskDrive | Where-Object { $_.InterfaceType -eq "USB" }
    $partitions = Get-WmiObject -Class Win32_DiskDriveToDiskPartition
    $logicalDisks = Get-WmiObject -Class Win32_LogicalDiskToPartition
    $volumes = Get-WmiObject -Class Win32_LogicalDisk | Where-Object { $_.DriveType -eq 2 }

    # Filter by drive letter if provided
    if ($DriveLetter) {
        $volumes = $volumes | Where-Object { $_.DeviceID -eq $DriveLetter }
    }

    # Create a custom object for each volume
    $results = foreach ($volume in $volumes) {
        $logicalDiskRel = $logicalDisks | Where-Object { $_.Dependent -match $volume.DeviceID }
        $partitionRel = $null
        $driveRel = $null

        if ($logicalDiskRel) {
            $partitionRel = $partitions | Where-Object { $_.Dependent -eq $logicalDiskRel.Antecedent }
            if ($partitionRel) {
                $driveRel = $usbDrives | Where-Object { $_.__Path -eq $partitionRel.Antecedent }
            }
        }

        # check if already present in policy
        $ind = Find-IntuneIndicator $driveRel

        # optionally check if BitLocker is enabled
        if ($global:runningAsAdmin -eq $true) {
            $volumes_bl = Get-WmiObject -Namespace "Root\CIMv2\Security\MicrosoftVolumeEncryption" -Class Win32_EncryptableVolume
            $volumes_bl = $volumes_bl | Where-Object { $_.DriveLetter -eq $volume.DeviceID }
        }
        else {
            $volumes_bl = $null
        }

        # Map ProtectionStatus
        #0	Protection Off	BitLocker is not actively protecting the volume. Encryption may be incomplete or disabled.
        #1	Protection On	BitLocker is actively protecting the volume. The encryption key is secured.
        #2	Protection Suspended	BitLocker protection is temporarily disabled. The volume remains encrypted, but the key is accessible in plaintext (e.g., during updates or maintenance).
        $statusText = switch ($volumes_bl.ProtectionStatus) {
            0 { "Protection Off" }
            1 { "Protection On" }
            2 { "Protection Suspended" }
            default { "Unknown" }
        }

        # Map VolumeType
        #0	Unknown	The system cannot determine the volume type. Might indicate an error or unsupported configuration.
        #1	Operating System Volume	The volume where Windows is installed. Requires boot-time protection and often uses TPM.
        #2	Fixed Data Volume	A non-OS internal drive (e.g., secondary HDD/SSD). Can be encrypted but doesn't require boot-time protection.
        #3	Removable Data Volume	External drives like USB sticks or external HDDs. Typically protected using BitLocker To Go.
        $typeText = switch ($volumes_bl.VolumeType) {
            0 { "Unknown" }
            1 { "Operating System Volume" }
            2 { "Fixed Data Volume" }
            3 { "Removable Data Volume" }
            default { "Unknown" }
        }

        $blinfo = [PSCustomObject]@{
            IsInit   = $volumes_bl.IsVolumeInitializedForProtection
            VolumeId = $volumes_bl.PersistentVolumeID
            Status   = $statusText
            Type     = $typeText
        }

        [PSCustomObject]@{
            DriveLetter                  = $volume.DeviceID
            VolumeName                   = $volume.VolumeName
            FileSystem                   = $volume.FileSystem
            SizeGB                       = [math]::Round($volume.Size / 1GB, 2)
            FreeSpaceGB                  = [math]::Round($volume.FreeSpace / 1GB, 2)
            UsedSpaceGB                  = [math]::Round(($volume.Size - $volume.FreeSpace) / 1GB, 2)
            LogicalName                  = if ($driveRel) { $driveRel.Caption } else { $null }
            FriendlyName                 = if ($driveRel) { $driveRel.Model } else { $null }
            InstanceId                   = if ($driveRel -and $driveRel.PNPDeviceID) { $driveRel.PNPDeviceID } else { "Unknown" }
            Manufacturer                 = if ($driveRel) { $driveRel.Manufacturer } else { $null }
            Status                       = if ($driveRel) { $driveRel.Status } else { $null }
            Class                        = "DiskDrive" # hardcoded for now
            DeviceID                     = if ($driveRel) { $driveRel.DeviceID } else { $null }
            HardwareIDs                  = if ($driveRel) { $driveRel.PNPDeviceID } else { $null }
            SystemName                   = if ($driveRel) { $driveRel.SystemName } else { $null }
            SerialNumber                 = if ($driveRel) { $driveRel.SerialNumber } else { $null }
            FirmwareRevision             = if ($driveRel) { $driveRel.FirmwareRevision } else { $null }
            MediaType                    = if ($driveRel) { $driveRel.MediaType } else { $null }
            Partitions                   = if ($driveRel) { $driveRel.Partitions } else { $null }
            BytesPerSector               = if ($driveRel) { $driveRel.BytesPerSector } else { $null }
            VolumeSerialNumber           = $volume.VolumeSerialNumber
            Compressed                   = $volume.Compressed
            SupportsFileBasedCompression = $volume.SupportsFileBasedCompression
            BitLockerInfo                = $blinfo
            IndicatorPresent             = $ind
        }
    }

    return $results
}

function Show-DriveInfo {
    param (
        [object] $Data
    )

    # sometimes we have double entries, filter for unique InstanceIDs
    $Data = $Data | Group-Object InstanceId | ForEach-Object { $_.Group[0] }

    # make sure we have a proper array
    if (-not ($Data -is [System.Collections.IEnumerable])) {
        $Data = @($Data)
    }

    $i = 1
    $total = $Data.Count
    foreach ($item in $Data) {
        Write-Info "Drive [ $i | $total ]"
        Write-Info "--------------+"
        $status = $true

        if ($item.IndicatorPresent -eq $false) {
            $status = $false
        }

        if ($status -eq $false) {
            Write-Warn "Status        | NOT OK"
            if ($global:skipIntune -eq $false) {
                Write-Warn "Indicator     | $($item.IndicatorPresent)"
            }
        }
        else {
            Write-OK  "Status        | OK"
            # we only care if the request itself succeeded
            if ($global:skipIntune -eq $false) {
                Write-OK  "Indicator     | $($item.IndicatorPresent)"
            }
            Write-Msg "Drive Letter  | $($item.DriveLetter)"
            Write-Msg "Volume Name   | $($item.VolumeName)"
            Write-Msg "File System   | $($item.FileSystem)"
            Write-Msg "Size          | $($item.SizeGB) GB"
            Write-Msg "Free Space    | $($item.FreeSpaceGB) GB"
            Write-Msg "Used Space    | $($item.UsedSpaceGB) GB"
        }

        if ($global:Verbose -eq $true) {
            Write-Info "System Name   | $($item.SystemName)"
            Write-Info "Logical Name  | $($item.LogicalName)"
            Write-Info "Friendly Name | $($item.FriendlyName)"
            Write-Info "Manufacturer  | $($item.Manufacturer)"
            Write-Info "Device ID     | $($item.DeviceID)"
            Write-Info "Class         | $($item.Class)"
            Write-Info "Media Type    | $($item.MediaType)"
            Write-Info "Partitions    | $($item.Partitions)"
            Write-Info "Bytes/Sector  | $($item.BytesPerSector)"
            Write-Info "Firmware Rev  | $($item.FirmwareRevision)"
            Write-Info "Serial Number | $($item.SerialNumber)"
            Write-Info "Volume Serial | $($item.VolumeSerialNumber)"
            Write-Info "Compressed    | $($item.Compressed)"
            Write-Info "Supports Comp | $($item.SupportsFileBasedCompression)"
            Write-Info "Hardware ID   | $($item.HardwareIDs)"
            if ($status -eq $false) {
                Write-Warn "Instance ID   | $($item.InstanceId)"
            }
            else {
                Write-Info "Instance ID   | $($item.InstanceId)"
            } 
        }

        if ($status -eq $false -and $global:Verbose -eq $false) {
            Write-Warn "Instance ID   | $($item.InstanceId)"
        } 

        if ($item.BitLockerInfo) {
            Show-BLVolumeInfo -item $item.BitLockerInfo
        } 

        Write-Info "--------------+"
        $i++
    }
}

function Get-IntuneSettingIndicators {
    if ($global:skipIntune -eq $true) {
        return $null
    }

    $headers = @{
        Authorization = "Bearer $($global:accessToken)"
        Accept        = "*/*"
    }
    
    $select_uri = "$($global:uri)?`$select=settinginstance"
    
    try {
        $response = Invoke-RestMethod -Uri $select_uri -Headers $headers -Method GET
    }
    catch {
        Write-Warn "$($_.Exception.Message)"
        $global:skipIntune = $true
        return $null
    }

    if ($response -and $response.PSObject.Properties.Name -contains "settingInstance") {
        Write-OK "Valid response received with [ settingInstance ]"
    }
    else {
        Write-Warn "Response does not contain [ settingInstance ]"
        $global:skipIntune = $true
        return $null
    }

    return $response
}

function Set-IntuneSettingIndicators {
    param (
        [PSCustomObject[]]$Data
    )

    # make sure we have backup
    if ($null -eq $global:IntuneIndicators) {
        Write-Warn "current Intune Indicators needed for POSTl"
        return
    }

    if ($global:skipIntune -eq $true) {
        Write-Warn "cannot set Intune indicators (broken API auth)"
        return
    }

    if ($Data.Count -eq 0) {
        Write-Warn "no indicators found in set"
        return
    }

    foreach ($item in $Data) {
        if ($item.IndicatorPresent -eq $true) {
            Write-OK "Found existing indicator [ $($item.LogicalName) ]"
        }
    }

    # we only care when no indicator is present
    $pool = $Data | Where-Object { $_.IndicatorPresent -eq $false }

    $check = Test-UserConsent $pool
    if ($check -eq $false) {
        Write-OK "skipping update"
        return
    }

    $body = Format-IntuneRequestBody $pool
    # safely update policy
    Update-Policy $body
}

function Update-Policy {
    param (
        [string]$Body
    )

    if ($Body -eq "") {
        Write-OK "no indicators to update"
        return
    }
    
    $headers = @{
        Authorization = "Bearer $($global:accessToken)"
        Accept        = "application/json"
    }

    $failed_update = $false

    try {
        Invoke-RestMethod -Uri $global:uri -Headers $headers -Method PUT -Body $Body -ContentType "application/json"
        Write-OK "successfully updated policy [ $($global:policyName) ]"
    }
    catch {
        $failed_update = $true
        Write-Warn "$($_.Exception.Message)"
        Write-Warn "Could not update Intune policy"
    }

    if ($failed_update) {
        $filePath = ".\ReusableSettings.json"
        try {
            $global:IntuneIndicators.settingInstance | ConvertTo-Json -Depth 20 -Compress | Out-File -FilePath $filePath -Encoding utf8
            Write-Warn "Dumped IntuneIndicators to file [ $filePath ]"
        }
        catch {
            Write-Warn "$($_.Exception.Message)"
        }
    }
}

function Format-IntuneRequestBody {
    param (
        [PSCustomObject[]]$Data
    )

    if ($Data.Count -eq 0) {
        return ""
    }

    # Prepare the settingInstance
    $si = $global:IntuneIndicators
    $children = $si.settingInstance.groupSettingCollectionValue[0].children

    # build our payload
    $newChildren = @()
    foreach ($item in $Data) {
        $instIdJson = Get-NewSettingInstanceEntry $item.InstanceId $item.LogicalName
        $newChildren += $instIdJson
    }

    # append the rest
    foreach ($child in $children) {
        # endpoint doesn't like ID
        if ($child.settingDefinitionId -eq "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_id") {
            continue
        }
        $newChildren += $child
    }

    # replace in JSON structure
    $si.settingInstance.groupSettingCollectionValue[0].children = $newChildren

    # Build the full request body
    $fullBody = @{
        "id"                  = $global:policyId
        "displayName"         = $global:policyName
        "description"         = $global:policyDescription
        "settingDefinitionId" = "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupId}_groupdata"
        "@odata.type"         = "#microsoft.graph.deviceManagementReusablePolicySetting"
        "settingInstance"     = $si.settingInstance
    }

    # Convert to JSON
    $jsonBody = $fullBody | ConvertTo-Json -Depth 20 -Compress

    return $jsonBody
}

