param(
    [Parameter(Mandatory = $true)][string]$Card,
    [switch]$IncludeWeston
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$appsDirectory = Join-Path $Card 'Roms\APPS'
if (-not (Test-Path -LiteralPath $appsDirectory -PathType Container)) {
    throw "找不到 $appsDirectory。请确认 -Card 指向 TF1 系统卡（不是 TF2 游戏卡）。"
}

$runtimeDefinitions = @(
    @{ Name = 'godot_4.7.1.squashfs'; Size = 24739840L; Md5 = '1ece785be5734220a4820675e9ec3c0c' }
)
if ($IncludeWeston) {
    $runtimeDefinitions += @{ Name = 'weston_pkg_0.2.squashfs'; Size = 55398400L; Md5 = '0a761c28877625861d9c9c4326664428' }
}

$runtimeSourceDirectory = Join-Path $root 'out\runtimes'
$needsDownload = $false
foreach ($runtime in $runtimeDefinitions) {
    $runtimePath = Join-Path $runtimeSourceDirectory $runtime.Name
    if (-not (Test-Path -LiteralPath $runtimePath -PathType Leaf)) { $needsDownload = $true; continue }
    $runtimeFile = Get-Item -LiteralPath $runtimePath
    $runtimeMd5 = (Get-FileHash -LiteralPath $runtimePath -Algorithm MD5).Hash.ToLowerInvariant()
    if ($runtimeFile.Length -ne $runtime.Size -or $runtimeMd5 -ne $runtime.Md5) { $needsDownload = $true }
}
if ($needsDownload) {
    $downloadScript = Join-Path $PSScriptRoot 'get_runtime.ps1'
    if ($IncludeWeston) { & $downloadScript -IncludeWeston }
    else { & $downloadScript }
}

foreach ($runtime in $runtimeDefinitions) {
    $runtimePath = Join-Path $runtimeSourceDirectory $runtime.Name
    if (-not (Test-Path -LiteralPath $runtimePath -PathType Leaf)) { throw "运行库下载后仍缺少文件：$runtimePath" }
    $runtimeFile = Get-Item -LiteralPath $runtimePath
    $runtimeMd5 = (Get-FileHash -LiteralPath $runtimePath -Algorithm MD5).Hash.ToLowerInvariant()
    if ($runtimeFile.Length -ne $runtime.Size -or $runtimeMd5 -ne $runtime.Md5) { throw "运行库校验失败：$($runtime.Name)" }
}

$runtimeTargetDirectory = Join-Path $appsDirectory 'pm_runtimes'
New-Item -ItemType Directory -Force $runtimeTargetDirectory | Out-Null
$copyFiles = @(
    @{ Source = (Join-Path $runtimeSourceDirectory 'godot_4.7.1.squashfs'); Target = (Join-Path $runtimeTargetDirectory 'godot_4.7.1.squashfs') }
)
if ($IncludeWeston) {
    $copyFiles += @{ Source = (Join-Path $runtimeSourceDirectory 'weston_pkg_0.2.squashfs'); Target = (Join-Path $runtimeTargetDirectory 'weston_pkg_0.2.squashfs') }
}
$copyFiles += @{ Source = (Join-Path $PSScriptRoot 'device\PM_install_runtime.sh'); Target = (Join-Path $appsDirectory 'PM_install_runtime.sh') }

foreach ($copyFile in $copyFiles) {
    $sourceHash = (Get-FileHash -LiteralPath $copyFile.Source -Algorithm SHA256).Hash
    if ((Test-Path -LiteralPath $copyFile.Target -PathType Leaf) -and (Get-FileHash -LiteralPath $copyFile.Target -Algorithm SHA256).Hash -eq $sourceHash) {
        Write-Output "SKIP：文件已存在且 SHA256 一致：$($copyFile.Target)"
        continue
    }
    Copy-Item -LiteralPath $copyFile.Source -Destination $copyFile.Target -Force
    $targetHash = (Get-FileHash -LiteralPath $copyFile.Target -Algorithm SHA256).Hash
    if ($targetHash -ne $sourceHash) { throw "复制后 SHA256 校验失败：$($copyFile.Target)" }
    Write-Output "已复制并校验：$($copyFile.Target)"
}

Write-Output '下一步：安全弹出 TF1，把 TF1 与 TF2 同时插入掌机，在 APPS 菜单运行 PM_install_runtime.sh。确认 pm_install_runtime.txt 成功后，从 TF2 的 Ports 菜单启动游戏。'
