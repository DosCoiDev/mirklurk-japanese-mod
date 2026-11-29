param([string]$GameDir)
. (Join-Path $PSScriptRoot 'Common.ps1')
$game = Resolve-Game $GameDir
$stateRoot = Join-Path $game '.mirklurk-ja'
$statePath = Join-Path $stateRoot 'installed.json'
if (-not (Test-Path -LiteralPath $statePath)) { throw 'No active installation backup found. No files were changed.' }
$state = Get-Content -LiteralPath $statePath -Raw -Encoding UTF8 | ConvertFrom-Json
$backup = Safe-Child $stateRoot $state.backupFolder
if ((Get-Sha (Join-Path $game 'data.win')) -ne $state.targetSha256) {
    throw 'data.win changed after install (possibly a game update). Refusing to overwrite. Keep .mirklurk-ja and use Steam file verification to return to the current official game.'
}
$allowed = @('data.win','Settings.ini','Languages/Chinese/Bestiary.ini','Languages/Chinese/Items.ini','Languages/Chinese/Keys.ini','Languages/Chinese/Nature.ini','Languages/Chinese/UI.ini')
if (@($state.files).Count -ne $allowed.Count) { throw 'Invalid backup manifest.' }
foreach ($r in $state.files) {
    if ($r.path -notin $allowed -or @($state.files | Where-Object {$_.path -eq $r.path}).Count -ne 1) { throw 'Invalid backup path.' }
    if ($r.existed -and (Get-Sha (Safe-Child $backup $r.path)) -ne $r.sha256) { throw "Damaged backup: $($r.path). No files were changed." }
}
$stamp = [DateTime]::UtcNow.ToString('yyyyMMddTHHmmssfffZ') + '-' + [Guid]::NewGuid().ToString('N').Substring(0,8)
$snapshot = Join-Path $stateRoot ('before-restore-' + $stamp)
$null = New-Item -ItemType Directory -Path $snapshot
# Preserve current files too, including settings edited since installation.
foreach ($r in $state.files) {
    $src = Safe-Child $game $r.path
    if (Test-Path -LiteralPath $src) {
        $dest = Safe-Child $snapshot $r.path
        $null = New-Item -ItemType Directory -Force -Path (Split-Path $dest)
        Copy-Item -LiteralPath $src -Destination $dest
        if ((Get-Sha $src) -ne (Get-Sha $dest)) { throw 'Pre-restore backup failed.' }
    }
}
$touched = @()
try {
    foreach ($r in $state.files) {
        $dest = Safe-Child $game $r.path
        $touched += $r.path
        if ($r.existed) {
            Copy-Item -LiteralPath (Safe-Child $backup $r.path) -Destination $dest -Force
            if ((Get-Sha $dest) -ne $r.sha256) { throw "Restore verification failed: $($r.path)." }
        } elseif (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest }
    }
} catch {
    $failure = $_
    foreach ($rel in $touched) {
        $src = Safe-Child $snapshot $rel
        $dest = Safe-Child $game $rel
        if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination $dest -Force }
        elseif (Test-Path -LiteralPath $dest) { Remove-Item -LiteralPath $dest }
    }
    throw "Restore failed; pre-restore files reinstated. Both backups retained. Error: $failure"
}
Move-Item -LiteralPath $statePath -Destination (Join-Path $stateRoot ('restored-' + $stamp + '.json'))
Write-Host 'Restored data.win, Chinese language files, and original Settings.ini.'
Write-Host "Original backup retained: $backup"
Write-Host "Pre-restore snapshot retained: $snapshot"
