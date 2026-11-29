Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-Sha([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($stream))).Replace('-','').ToLowerInvariant() }
    finally { $sha.Dispose(); $stream.Dispose() }
}
function Resolve-Game([string]$GameDir) {
    if ([string]::IsNullOrWhiteSpace($GameDir)) {
        Add-Type -AssemblyName System.Windows.Forms
        $dlg = New-Object System.Windows.Forms.FolderBrowserDialog
        $dlg.Description = 'Select the Mirklurk folder containing data.win and Mirklurk.exe'
        if ($dlg.ShowDialog() -ne 'OK') { throw 'Cancelled.' }
        $GameDir = $dlg.SelectedPath
        $dlg.Dispose()
    }
    $dir = (Resolve-Path -LiteralPath $GameDir).ProviderPath
    foreach ($name in @('Mirklurk.exe','data.win')) {
        if (-not (Test-Path -LiteralPath (Join-Path $dir $name) -PathType Leaf)) {
            throw "Not a game folder: missing $name"
        }
    }
    # Do not replace a file that the selected game instance is using.
    $exe = Join-Path $dir 'Mirklurk.exe'
    foreach ($p in @(Get-Process -Name Mirklurk -ErrorAction SilentlyContinue)) {
        try { $processPath = $p.Path } catch { throw 'Close Mirklurk before continuing.' }
        if (-not $processPath -or $processPath -eq $exe) { throw 'Close Mirklurk before continuing.' }
    }
    return $dir
}
function Write-Json([object]$Value, [string]$Path) {
    $text = ConvertTo-Json -InputObject $Value -Depth 12
    [IO.File]::WriteAllText($Path, $text, (New-Object Text.UTF8Encoding($false)))
}
function Safe-Child([string]$Root, [string]$Relative) {
    if ([IO.Path]::IsPathRooted($Relative)) { throw 'Absolute path in manifest.' }
    $rootFull = [IO.Path]::GetFullPath($Root).TrimEnd('\') + '\'
    $full = [IO.Path]::GetFullPath((Join-Path $Root $Relative))
    if (-not $full.StartsWith($rootFull,[StringComparison]::OrdinalIgnoreCase)) { throw 'Path outside target folder.' }
    return $full
}
function Verify-Payload([object]$Manifest, [string]$Package) {
    foreach ($f in $Manifest.payload) {
        $path = Safe-Child $Package $f.path
        if ((Get-Sha $path) -ne $f.sha256) { throw "Package checksum mismatch: $($f.path)" }
    }
}
function Write-Chinese-Setting([string]$Source, [string]$Destination) {
    $bom = $false
    if (Test-Path -LiteralPath $Source) {
        $bytes = [IO.File]::ReadAllBytes($Source)
        $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 239 -and $bytes[1] -eq 187 -and $bytes[2] -eq 191
        $enc = New-Object Text.UTF8Encoding($false,$true)
        $txt = $enc.GetString($bytes)
        if ($bom) { $txt = $txt.Substring(1) }
        if ($txt -match '(?m)^Language\s*=') {
            $txt = [regex]::Replace($txt,'(?m)^Language\s*=[^\r\n]*','Language="Chinese"')
        } elseif ($txt -match '(?m)^\[Settings\]') {
            $txt = [regex]::Replace($txt,'(?m)^\[Settings\](\r?\n|$)', '[Settings]$1Language="Chinese"$1')
        } else { throw 'Settings.ini has no [Settings] section.' }
    } else { $txt = "[Settings]`r`nLanguage=`"Chinese`"`r`n" }
    [IO.File]::WriteAllText($Destination,$txt,(New-Object Text.UTF8Encoding($bom)))
}
