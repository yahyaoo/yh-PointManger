$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$destinationDirectory = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $destinationDirectory | Out-Null
Add-Type -AssemblyName System.IO.Compression
foreach ($port in @('sproutvalley', 'kazura')) {
    $portDirectory = Join-Path $root "ports\$port"
    $portJsonPath = Join-Path $portDirectory "$port\port.json"
    $metadata = Get-Content -Raw -LiteralPath $portJsonPath | ConvertFrom-Json
    $archivePath = Join-Path $destinationDirectory $metadata.name
    $archiveStream = [IO.File]::Open($archivePath, [IO.FileMode]::Create, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
    $archive = [IO.Compression.ZipArchive]::new($archiveStream, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($item in $metadata.items) {
            if ([IO.Path]::GetFileName($item) -ieq 'README.md') { continue }
            $source = Join-Path $portDirectory $item
            if (Test-Path -LiteralPath $source -PathType Container) {
                Get-ChildItem -LiteralPath $source -Recurse -File | Where-Object { $_.Name -ne 'README.md' } | ForEach-Object {
                    $relative = $_.FullName.Substring($portDirectory.Length).TrimStart('\') -replace '\\', '/'
                    $entry = $archive.CreateEntry($relative, [IO.Compression.CompressionLevel]::Optimal)
                    $entryStream = $entry.Open()
                    try { $fileStream = [IO.File]::OpenRead($_.FullName); try { $fileStream.CopyTo($entryStream) } finally { $fileStream.Dispose() } }
                    finally { $entryStream.Dispose() }
                }
            }
            else {
                $entry = $archive.CreateEntry($item, [IO.Compression.CompressionLevel]::Optimal)
                $entryStream = $entry.Open()
                try { $fileStream = [IO.File]::OpenRead($source); try { $fileStream.CopyTo($entryStream) } finally { $fileStream.Dispose() } }
                finally { $entryStream.Dispose() }
            }
        }
        Write-Output "已创建 $archivePath"
    }
    finally { $archive.Dispose(); $archiveStream.Dispose() }
}
