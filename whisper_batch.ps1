# ===========================
# Bulk Whisper Subtitle Script (Auto Folder)
# ===========================

# Get the directory where this script is located
$ScriptPath = $PSScriptRoot

# Move into that directory
Set-Location $ScriptPath

# Log file for progress
$LogFile = Join-Path $ScriptPath "whisper_batch_log.txt"
Add-Content $LogFile "==== Whisper Batch Run Started: $(Get-Date) ===="

# Get all .mp4 files that do NOT already have a .srt
$FilesToProcess = Get-ChildItem -Path $ScriptPath -Filter *.mp4 | Where-Object {
    -not (Test-Path ($_.FullName -replace '\.mp4$','.srt'))
}

Write-Host "Found $($FilesToProcess.Count) files to process."
Add-Content $LogFile "Found $($FilesToProcess.Count) files to process."

# Loop over files
foreach ($file in $FilesToProcess) {
    Write-Host "Processing $($file.Name) ..."
    Add-Content $LogFile "Processing $($file.Name) ..."

    try {
        whisper $file.FullName --model large --device cuda --output_format srt --language English
        Write-Host "Success: $($file.Name)"
        Add-Content $LogFile "Success: $($file.Name)"
    } catch {
        Write-Host "Failed: $($file.Name). Skipping..."
        Add-Content $LogFile "Failed: $($file.Name). Skipping..."
    }
}

Add-Content $LogFile "==== Whisper Batch Run Completed: $(Get-Date) ===="
Write-Host "All done! Check $LogFile for details."
