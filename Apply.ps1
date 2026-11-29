param([string]$GameDir)
. (Join-Path $PSScriptRoot 'Common.ps1')
$game = Resolve-Game $GameDir
$manifest = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'manifest.json') -Raw -Encoding UTF8 | ConvertFrom-Json
Verify-Payload $manifest $PSScriptRoot
$dataPath = Join-Path $game 'data.win'
$current = Get-Sha $dataPath
$stateRoot = Join-Path $game '.mirklurk-ja'
$statePath = Join-Path $stateRoot 'installed.json'
if ($current -eq $manifest.targetSha256 -and (Test-Path -LiteralPath $statePath)) {
    foreach ($f in $manifest.languages) {
        if ((Get-Sha (Safe-Child $game $f.path)) -ne $f.sha256) { throw 'Japanese INI changed. Restore before reapplying.' }
    }
    Write-Host 'Already installed. Select Chinese in the game language menu.'
    exit 0
}
if ($current -ne $manifest.sourceSha256) {
    throw "Unsupported data.win. Required SHA256: $($manifest.sourceSha256). Found: $current. No files were changed."
}
if (Test-Path -LiteralPath $statePath) { throw 'An active backup already exists. Run Restore.ps1 first.' }
if ((Get-Item -LiteralPath $game).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw 'Use the real game folder, not a directory link.' }
$null = New-Item -ItemType Directory -Force -Path $stateRoot
$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ') + '-' + [Guid]::NewGuid().ToString('N').Substring(0,8)
$backup = Join-Path $stateRoot ('backup-' + $stamp)
$stage = Join-Path $stateRoot ('stage-' + $stamp)
$null = New-Item -ItemType Directory -Path $backup,$stage
$paths = @('data.win') + @($manifest.languages | ForEach-Object {$_.path}) + @('Settings.ini')
$records = @()
foreach ($rel in $paths) {
    $src = Safe-Child $game $rel
    $dest = Safe-Child $backup $rel
    $exists = Test-Path -LiteralPath $src -PathType Leaf
    $hash = $null
    if ($exists) {
        $hash = Get-Sha $src
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
        Copy-Item -LiteralPath $src -Destination $dest
        if ((Get-Sha $dest) -ne $hash) { throw "Backup verification failed: $rel" }
    }
    $records += [pscustomobject]@{path=$rel;existed=$exists;sha256=$hash}
}
if ((Get-Sha (Join-Path $backup 'data.win')) -ne $manifest.sourceSha256) { throw 'Original changed during backup.' }
$state = [pscustomobject]@{modVersion=$manifest.modVersion;backupFolder=(Split-Path $backup -Leaf);game=$game;files=$records;sourceSha256=$manifest.sourceSha256;targetSha256=$manifest.targetSha256}
Write-Json $state (Join-Path $backup 'backup.json')
$stagedData = Join-Path $stage 'data.win'
& (Join-Path $PSScriptRoot 'tools\xdelta3.exe') -d -s (Join-Path $backup 'data.win') (Join-Path $PSScriptRoot 'patch\data.win.xdelta') $stagedData
if ($LASTEXITCODE -ne 0 -or (Get-Sha $stagedData) -ne $manifest.targetSha256) { throw 'Patch generation failed. Originals were not replaced.' }
foreach ($f in $manifest.languages) {
    $dest = Safe-Child $stage $f.path
    $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
    Copy-Item -LiteralPath (Safe-Child $PSScriptRoot $f.path) -Destination $dest
}
Write-Chinese-Setting (Join-Path $game 'Settings.ini') (Join-Path $stage 'Settings.ini')
$touched = @()
try {
    foreach ($rel in $paths) {
        $dest = Safe-Child $game $rel
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
        $touched += $rel
        Copy-Item -LiteralPath (Safe-Child $stage $rel) -Destination $dest -Force
        if ((Get-Sha $dest) -ne (Get-Sha (Safe-Child $stage $rel))) { throw "Copy verification failed: $rel" }
    }
    Write-Json $state $statePath
} catch {
    $failure = $_
    foreach ($rel in $touched) {
        $r = $records | Where-Object {$_.path -eq $rel}
        $dest = Safe-Child $game $rel
        if ($r.existed) { Copy-Item -LiteralPath (Safe-Child $backup $rel) -Destination $dest -Force }
        elseif (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest }
    }
    throw "Install failed; originals restored. Backup: $backup. Error: $failure"
}
# Delete only this verified staging directory, and retain every original backup.
$verifiedStage = Safe-Child $stateRoot (Split-Path $stage -Leaf)
if ($verifiedStage -ne [IO.Path]::GetFullPath($stage)) { throw 'Invalid staging directory.' }
Remove-Item -LiteralPath $verifiedStage -Recurse -Force
Write-Host "Installed Japanese MOD $($manifest.modVersion)."
Write-Host 'Chinese is now selected. The Chinese slot contains Japanese.'
Write-Host "Verified original backup: $backup"
