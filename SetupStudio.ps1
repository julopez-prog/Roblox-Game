# Run with Studio open. Install only the two game media files.
$ErrorActionPreference = 'Stop'
$paths = Get-Process RobloxStudioBeta | Select-Object -ExpandProperty Path -Unique
foreach ($exe in $paths) {
    $content = Join-Path (Split-Path -Parent $exe) 'content'
    foreach ($entry in @('textures/Harbor.png','sounds/TurnBell.wav')) {
        $folder = Join-Path (Join-Path $content (Split-Path $entry -Parent)) 'TidewatchM1'
        $source = Join-Path $PSScriptRoot (Split-Path $entry -Leaf)
        $target = Join-Path $folder (Split-Path $entry -Leaf)
        New-Item -Path $folder -ItemType Directory -Force | Out-Null
        if (!(Test-Path -LiteralPath $target)) {
            Copy-Item -LiteralPath $source -Destination $target
        }
        if ((Get-FileHash $source).Hash -ne (Get-FileHash $target).Hash) {
            throw "A different file exists at $target"
        }
        Write-Output "Verified $target"
    }
}
