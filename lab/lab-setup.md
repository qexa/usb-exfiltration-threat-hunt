# Lab Setup – USB Exfiltration Hunt

> **Warning:** Run these steps only on lab systems you own. Do not test on production devices.

## 1) Windows Auditing
- Enable **Object Access** auditing via Local Security Policy or GPO:
  - `Security Settings > Local Policies > Audit Policy > Audit object access` → **Success, Failure**
- Enable **Removable Storage** auditing (Windows 10/11 Enterprise/Pro).

## 2) Microsoft Defender for Endpoint (if available)
- Ensure the endpoint is **onboarded** and Advanced Hunting is enabled.
- Confirm `DeviceEvents`, `DeviceFileEvents`, `DeviceProcessEvents` are populated.

## 3) Prepare Sensitive Folder
Create a folder with mock “sensitive” files for the simulation, e.g.:
```
C:\Lab\Finance\Q1-Reports
```
Populate it with dummy `.docx`, `.xlsx`, `.pdf` files (the provided script can create these).

## 4) Prepare a Removable Drive
- Insert a USB drive and note its drive letter (e.g., `E:`).  
  *No USB?* Create a folder `C:\Lab\USB-E` to **simulate** a removable drive for lab only.

## 5) Run the Simulation
From an elevated PowerShell in the repo root:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\lab\scripts\simulate-usb-exfiltration.ps1 -CreateDummyFiles -SourceDir 'C:\Lab\Finance\Q1-Reports' -UsbDrive E: -NumFiles 8
```
> The script avoids destructive actions by default.

## 6) Hunt
- Run the KQL queries from `queries\defender_kql` in Defender Advanced Hunting (or adapt to your SIEM).
- Capture screenshots of results for your report.

## 7) Clean Up
- Remove dummy files and disconnect the USB drive after testing.
