param([switch]$IncludeWeston)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$outputDirectory = Join-Path $root 'out\runtimes'
New-Item -ItemType Directory -Force $outputDirectory | Out-Null
$runtimes = @(
    @{ Name = 'godot_4.7.1.squashfs'; Size = 24739840L; Md5 = '1ece785be5734220a4820675e9ec3c0c'; Url = 'https://github.com/PortsMaster/PortMaster-New/releases/download/2026-08-05_0732/godot_4.7.1.squashfs' }
)
if ($IncludeWeston) {
    $runtimes += @{ Name = 'weston_pkg_0.2.squashfs'; Size = 55398400L; Md5 = '0a761c28877625861d9c9c4326664428'; Url = 'https://github.com/PortsMaster/PortMaster-New/releases/download/2025-07-24_0745/weston_pkg_0.2.squashfs' }
}
foreach ($runtime in $runtimes) {
    $destination = Join-Path $outputDirectory $runtime.Name
    $temporary = "$destination.download"
    & curl.exe --fail --location --silent --show-error --proxy 'socks5h://127.0.0.1:10808' --output $temporary $runtime.Url
    if ($LASTEXITCODE -ne 0) { throw "运行库下载失败：$($runtime.Name)" }
    $file = Get-Item -LiteralPath $temporary
    $md5 = (Get-FileHash -LiteralPath $temporary -Algorithm MD5).Hash.ToLowerInvariant()
    if ($file.Length -ne $runtime.Size -or $md5 -ne $runtime.Md5) { throw "运行库大小或 MD5 不匹配：$($runtime.Name)" }
    Move-Item -LiteralPath $temporary -Destination $destination -Force
    Write-Output "已下载并校验 $($runtime.Name)（$($runtime.Size) 字节，MD5 $md5）"
}
