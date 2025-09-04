<#
.SYNOPSIS
    Simulate USB exfiltration for an educational lab (safe by default).

.DESCRIPTION
    Copies dummy "sensitive" files to a removable drive (or a simulated path)
    to generate telemetry for a USB exfiltration threat hunt.

    By default, NO logs are cleared and the script is safe for lab use.
    Only run in an isolated environment you own.

.PARAMETER SourceDir
    Directory containing files to copy. If -CreateDummyFiles is set, this will be created/populated.

.PARAMETER UsbDrive
    Drive letter for the USB (e.g., E:). If not present, a simulated path is used.

.PARAMETER CreateDummyFiles
    Creates dummy .docx/.xlsx/.pdf files in SourceDir for testing.

.PARAMETER NumFiles
    Number of dummy files to create when -CreateDummyFiles is set (default: 10).

.PARAMETER ClearLogs
    If set, WILL ATTEMPT to clear Windows logs (NOT RECOMMENDED). Off by default.

.PARAMETER IUnderstand
    Safety confirmation switch required for -ClearLogs to run.

.EXAMPLE
    .\simulate-usb-exfiltration.ps1 -CreateDummyFiles -SourceDir 'C:\Lab\Finance\Q1-Reports' -UsbDrive E: -NumFiles 8

#>
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$SourceDir = "C:\Lab\Finance\Q1-Reports",
    [string]$UsbDrive = "E:",
    [switch]$CreateDummyFiles,
    [int]$NumFiles = 10,
    [switch]$ClearLogs,
    [switch]$IUnderstand
)

function New-DummyFiles {
    param([string]$Path, [int]$Count = 10)
    if (-not (Test-Path $Path)) { New-Item -ItemType Directory -Path $Path | Out-Null }
    1..$Count | ForEach-Object {
        $name = ("Q{0}-Report-{1:00}" -f (Get-Random -Minimum 1 -Maximum 4), $_)
        $content = ("Confidential sample data {0}`r`n{1}" -f (Get-Date), (New-Guid))
        Set-Content -LiteralPath (Join-Path $Path "$name.docx") -Value $content -Encoding UTF8
        Set-Content -LiteralPath (Join-Path $Path "$name.xlsx") -Value $content -Encoding UTF8
        Set-Content -LiteralPath (Join-Path $Path "$name.pdf")  -Value $content -Encoding UTF8
    }
    Write-Host "Created $Count dummy files in $Path"
}

function Get-UsbTargetPath {
    param([string]$Drive)
    if (Test-Path $Drive) {
        return $Drive
    } else {
        $sim = "C:\Lab\USB-SIM"
        if (-not (Test-Path $sim)) { New-Item -ItemType Directory -Path $sim | Out-Null }
        Write-Warning "USB drive $Drive not found. Using simulated path: $sim"
        return $sim
    }
}

try {
    if ($CreateDummyFiles) {
        New-DummyFiles -Path $SourceDir -Count $NumFiles
    }

    $target = Get-UsbTargetPath -Drive $UsbDrive
    if (-not (Test-Path $SourceDir)) {
        throw "SourceDir not found: $SourceDir"
    }

    Write-Host "Copying files from $SourceDir to $target"
    $files = Get-ChildItem -LiteralPath $SourceDir -File -Recurse | Where-Object { $_.Extension -in ".docx",".xlsx",".pdf" }
    foreach ($f in $files) {
        $dest = Join-Path $target $f.Name
        Copy-Item -LiteralPath $f.FullName -Destination $dest -Force
    }
    Write-Host "Copied $($files.Count) files."

    if ($ClearLogs) {
        if (-not $IUnderstand) {
            Write-Warning "ClearLogs requested but -IUnderstand not specified. Skipping log clear for safety."
        } else {
            Write-Warning "About to clear Windows logs for lab purposes ONLY."
            if ($PSCmdlet.ShouldProcess("Windows Event Logs", "Clear")) {
                wevtutil cl Security
                wevtutil cl System
            }
        }
    }

    Write-Host "Simulation complete. Generate your hunts and capture screenshots."
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}
