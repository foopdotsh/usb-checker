# USB Checker

**Collects WMI object data from connected USB drives and uploads the information to Intune using the Beta API for reusable settings groups.**

Leave it to Microsoft and OpenAI to summarize a weekend I guess ...

This is a small tool I wrote to automate the annoying process of having to manually configure each USB drive I wanted to nudge past my Intune ASR Block Policy.
If you want more background, [here](https://learn.microsoft.com/en-us/intune/intune-service/protect/endpoint-security-asr-policy) [are](https://learn.microsoft.com/en-us/intune/intune-service/protect/reusable-settings-groups) [some](https://learn.microsoft.com/en-us/intune/intune-service/protect/reusable-settings-groups#add-reusable-groups-to-a-device-control-profile) [pointers](https://learn.microsoft.com/en-us/defender-endpoint/overview-attack-surface-reduction).


## Requirements

- PowerShell and `Get-WmiObject` permissions.
- Optionally local admin permissions for BitLocker volume info
- Access to Intune, configuration of it is left up to the user
- In this example, Azure App Registration and the corresponding Client Secret is used
- This is bad practice, don't care about it since it was a dev Tenant and just needed for the API permission (`DeviceManagementConfiguration.ReadWrite.All`).
- Implement sensible auth yourself :p

## Usage

```txt
PS> .\usb-checker.ps1 -h
[ ✴️ ] +----------------------------------------------------------------------------------------+
[ ✴️ ] | Usage: .\usb-checker.ps1 -option <argument>                                            |
[ ✴️ ] +-----------------------+----------------------------------------------------------------+
[ ✴️ ] | -drive <string>       | show only information about the USB device mounted at <string> |
[ ✴️ ] | -verbose              | print all details                                              |
[ ✴️ ] | -help                 | show this helptext and exit                                    |
[ ✴️ ] +-----------------------+----------------------------------------------------------------+
[ ✴️ ] | Examples                                                                               |
[ ✴️ ] | .\usb-checker.ps1 -drive E                                    (accepts both E: and E)  |
[ ✴️ ] | .\usb-checker.ps1 -help                                                                |
[ ✴️ ] | .\usb-checker.ps1 -verbose                                                             |
[ ✴️ ] +----------------------------------------------------------------------------------------+
```

## Screenshots

- See our orignal Policy with manually added test data

![orignal](screenshots/policy_original.png)

- Plug in USB drive, execute script

![run](screenshots/run.png)

- Refresh Policy

![updated](screenshots/updated_policy.png)

- Entry was added with `InstancePathId`

![ipath](screenshots/ipath.png)

- Re-executing the Script skips update

![skip](screenshots/skip.png)

- When multiple drives are connected, only update those not already present in policy (Note: drive `D:` actually had no FileSystem in this example)

![diff](screenshots/diff.png)


## Notes

- after running this script, remove the drive, sync Intune policy and then re-insert the drive to make sure everything is synced-up properly
- Intune is crappy sometimes with fast updates
- util.PSM1 needs to be saved UTF8 with BOM (ByteOrderMark) for the ASCII logo to work
- file needs to start the bytes `0xEF 0xBB 0xBF`

```txt
PS> Get-Content .\util.PSM1 -Encoding Byte | Format-Hex

       Path:

       00 01 02 03 04 05 06 07 08 09 0A 0B 0C 0D 0E 0F

       00000000   EF BB BF 23 20 70 61 72 73 69 6E 67 20 6C 6F 67  ï»¿# parsing log  <<<---  see starting Bytes !
       00000010   69 63 20 69 73 20 73 75 70 65 72 20 6D 65 73 73  ic is super mess
       00000020   79 20 64 75 65 20 74 6F 20 6D 69 78 69 6E 67 20  y due to mixing
       00000030   64 65 66 69 6E 69 74 69 6F 6E 73 20 61 6E 64 20  definitions and
```

- manually updating the policy in Intune sends a HTTP (PUT) request to the endpoint
- it contains the following json payload (example data)
- we "inject" our own record into this structure

```json
{
    "id": "b68bf63a-1a9d-46bd-b015-c8e3cd7b03c3",
    "displayName": "DevPolicy",
    "description": "USB checker",
    "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata",
    "settingInstance": {
        "@odata.type": "#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance",
        "groupSettingCollectionValue": [
            {
                "children": [
                    {
                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance",
                        "groupSettingCollectionValue": [
                            {
                                "children": [
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_name",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "burp_1"
                                        }
                                    },
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_instancepathid",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "1234"
                                        }
                                    }
                                ]
                            }
                        ],
                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist"
                    },
                    {
                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance",
                        "groupSettingCollectionValue": [
                            {
                                "children": [
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_name",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "manual_1"
                                        }
                                    },
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_instancepathid",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "123"
                                        }
                                    }
                                ]
                            }
                        ],
                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist"
                    },
                    {
                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance",
                        "groupSettingCollectionValue": [
                            {
                                "children": [
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_name",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "manual_2"
                                        }
                                    },
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_vid_pid",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "100_100"
                                        }
                                    }
                                ]
                            }
                        ],
                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist"
                    },
                    {
                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationGroupSettingCollectionInstance",
                        "groupSettingCollectionValue": [
                            {
                                "children": [
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_name",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "burp_2"
                                        }
                                    },
                                    {
                                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationSimpleSettingInstance",
                                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist_instancepathid",
                                        "simpleSettingValue": {
                                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationStringSettingValue",
                                            "value": "1813"
                                        }
                                    }
                                ]
                            }
                        ],
                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_descriptoridlist"
                    },
                    {
                        "@odata.type": "#microsoft.graph.deviceManagementConfigurationChoiceSettingInstance",
                        "choiceSettingValue": {
                            "@odata.type": "#microsoft.graph.deviceManagementConfigurationChoiceSettingValue",
                            "children": [],
                            "value": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_matchtype_matchany"
                        },
                        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata_matchtype"
                    }
                ]
            }
        ],
        "settingDefinitionId": "device_vendor_msft_defender_configuration_devicecontrol_policygroups_{groupid}_groupdata"
    },
    "@odata.type": "#microsoft.graph.deviceManagementReusablePolicySetting"
}
```
