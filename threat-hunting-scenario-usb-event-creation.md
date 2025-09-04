# Threat Hunt Scenario Creation Document – USB Exfiltration

## Reason for the Hunt
**Management directive:** The CIO requested verification for potential insider threats after industry news highlighted employees using unauthorized USB drives to copy sensitive files prior to resignation.

## Threat Scenario
A malicious insider uses a personal USB drive to copy sensitive documents and attempts to hide their activity by clearing log traces.

## Steps the "Bad Actor" Took
1. Insert unauthorized USB storage.
2. Access sensitive docs in `C:\Users\<username>\Documents\Finance\`.
3. Copy files to the USB drive.
4. Attempt to clear recent history and logs.

## Log Sources & Expected Events
- **Windows Security**: 4663 (Object Access), 4660 (Object Deleted)
- **Windows System**: Kernel-PnP device arrival/removal events
- **EDR**: External device mount, mass file copy activity, suspicious process execution

## Indicators of Compromise (IoCs)
- USB mount followed by a burst of 4663 object access events.
- Writes to `E:\` / `F:\` removable paths.
- Off-hours access from unusual users/hosts.

## Hypothesis
If USB exfiltration occurs, then we will see a device mount event, followed by file access/copy to removable media, and possibly an attempt to clear logs.

## Hunt Queries (KQL)

### USB Device Insertion
```kql
DeviceEvents
| where ActionType == "DeviceMounted"
| where AdditionalFields contains "USB"
```

### File Copy to Removable Drive
```kql
DeviceFileEvents
| where FolderPath startswith "E:\" or FolderPath startswith "F:\"
| where FileName matches regex @".*\.(docx|xlsx|pdf|pptx)$"
```

### Suspicious Log Clear Attempts
```kql
DeviceProcessEvents
| where ProcessCommandLine has_any ("wevtutil cl", "Clear-EventLog")
```

## Detection Opportunity
Correlate device mount → mass file copy → log clearing. Prioritize sensitive directory access and anomalous users.

## Expected Outcome
Determine whether unauthorized USB exfiltration took place, which hosts/users were involved, and recommend controls (e.g., device control, policy, alerting).
