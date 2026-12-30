# Run with the Windows Studio version you will use for testing open.
$ErrorActionPreference = 'Stop'
$paths = Get-Process RobloxStudioBeta | Select-Object -ExpandProperty Path -Unique
foreach ($exe in $paths) {
    $dir = Join-Path (Split-Path -Parent $exe) 'content/sounds/CloudmarchR4'
    New-Item -Path $dir -ItemType Directory -Force | Out-Null
    foreach ($name in (Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'Audio') -Filter '*.ogg' | Select-Object -ExpandProperty BaseName)) {
        $src = Join-Path $PSScriptRoot "Audio/$name.ogg"
        $dst = Join-Path $dir "$name.ogg"
        if (!(Test-Path -LiteralPath $dst)) { Copy-Item -LiteralPath $src -Destination $dst }
        if ((Get-FileHash -LiteralPath $src).Hash -ne (Get-FileHash -LiteralPath $dst).Hash) { throw "Different file at $dst" }
        Write-Output "Verified $dst"
    }
}
