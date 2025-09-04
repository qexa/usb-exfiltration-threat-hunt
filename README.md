# USB Exfiltration – Threat Hunting Scenario (Complete Lab & Report)

**Goal:** Reproduce and detect an insider attempting to exfiltrate sensitive files to a **USB storage device**.
This repository contains:
- ✅ A pre-filled **Threat Hunt Report** (`README.md`)
- ✅ A **Scenario Creation Document** (`threat-hunting-scenario-usb-event-creation.md`)
- ✅ Ready-to-run **KQL** queries (`queries/defender_kql/*.kql`)
- ✅ **PowerShell** simulation script for a safe lab (`lab/scripts/simulate-usb-exfiltration.ps1`)
- ✅ Lab setup guidance (`lab/lab-setup.md`)
- ✅ Templates to reuse (`templates/*.md`)

> **Use responsibly:** This content is for **educational lab use only** on systems you own. See `SECURITY.md`.

---

## Scenario Overview
A suspected insider attempted to exfiltrate sensitive company documents using an unauthorized USB storage device.
The hunt was initiated after a **management directive** following industry reports of insider data theft.

**Date executed:** 2025-09-04  
**Environment:** Microsoft Defender for Endpoint (Advanced Hunting), Windows 10/11 host

---

## Hypothesis
If an employee exfiltrates files via USB, we should observe:
1. USB device connection logs.
2. File access/copy events to a removable drive.
3. Potential attempts to delete logs or hide activity.

---

## Data Sources
- **Windows Security Logs**
  - Event ID **4663** (Object Access)
  - Event ID **4660** (Object Deleted)
- **Windows System Logs**
  - Kernel-PnP (device arrival)
- **Microsoft Defender (EDR)**
  - `DeviceEvents` (e.g., `DeviceMounted`)
  - `DeviceFileEvents` (file copies to external media)
  - `DeviceProcessEvents` (log-clearing attempts, e.g., `wevtutil cl`)

---

## Hunt Queries (KQL)

> Full queries are also saved under [`queries/defender_kql`](queries/defender_kql).

**USB Device Insertion**
```kql
DeviceEvents
| where ActionType == "DeviceMounted"
| where AdditionalFields contains "USB"
```

**File Copy to USB Drive**
```kql
DeviceFileEvents
| where FolderPath startswith "E:\" or FolderPath startswith "F:\"
| where FileName matches regex @".*\.(docx|xlsx|pdf|pptx)$"
```

**Suspicious Log Clearing Attempts**
```kql
DeviceProcessEvents
| where ProcessCommandLine has_any ("wevtutil cl", "Clear-EventLog")
```

---

## Findings (Sample)
- A **USB drive** was mounted on **Host: FINANCE-WS01** at **10:42 AM**.
- User **jdoe** accessed **15 documents** under `C:\Users\jdoe\Documents\Finance\Q1-Reports`.
- The same files were written to `E:\` within 5 minutes.
- A subsequent **PowerShell** command referenced `wevtutil cl Security` (attempt to clear logs).

> Replace these samples with your **real screenshots and exact query results** from your lab run.  
> Put images in `assets/screenshots/` and embed them in this README.

---

## Conclusion
The hypothesis was **validated**. Evidence indicates user **jdoe** attempted USB-based exfiltration and attempted to cover their tracks.

---

## Recommendations
1. **Immediate Response**
   - Disable account `jdoe` and image **FINANCE-WS01** for forensics.
2. **Preventive Controls**
   - Enforce Group Policy to **block unauthorized removable media**.
   - Apply **Defender device control** rules for USB.
   - Alert on **mass file copy** and **log clearing** behavior.
3. **Awareness**
   - Insider threat training and periodic policy reminders.

---

## Repo Structure
```
.
├─ README.md                               # This report
├─ threat-hunting-scenario-usb-event-creation.md
├─ templates/
│  ├─ threat-hunt-scenario-template.md
│  └─ threat-hunt-report-template.md
├─ queries/
│  └─ defender_kql/
│     ├─ usb_device_insertion.kql
│     ├─ file_copy_to_usb.kql
│     └─ suspicious_log_clearing.kql
├─ lab/
│  ├─ lab-setup.md
│  └─ scripts/
│     └─ simulate-usb-exfiltration.ps1
├─ assets/
│  └─ screenshots/.keep
├─ .github/workflows/validate.yml
├─ SECURITY.md
├─ CODE_OF_CONDUCT.md
├─ CONTRIBUTING.md
├─ LICENSE
└─ .gitignore
```

---

## Quick Start
1. **Prepare lab**: Follow [`lab/lab-setup.md`](lab/lab-setup.md) to enable auditing and Defender telemetry.
2. **Simulate**: Insert a removable drive (or use a mounted path) and run the script:
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   .\lab\scripts\simulate-usb-exfiltration.ps1 -CreateDummyFiles -UsbDrive E: -NumFiles 8
   ```
3. **Hunt**: Run the KQL queries in Defender (or your SIEM) from `queries/defender_kql`.
4. **Document**: Replace sample findings in this README with your screenshots and results.
5. **Share**: Push to GitHub as portfolio evidence of your end‑to‑end threat hunt.

---

## Credits
- Scenario authored as part of a learning lab. Inspired by common insider threat exfiltration patterns.
