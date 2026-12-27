param(
    [Parameter(Mandatory = $true)][string]$Card,
    [Parameter(Mandatory = $true)][ValidateSet('sproutvalley', 'kazura')][string]$Port,
    [Parameter(Mandatory = $true)][string]$Zip,
    [switch]$WithImgs = $true
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$sourcePort = Join-Path $root "ports\$Port"
$targetPort = Join-Path $Card 'Roms\PORTS'
New-Item -ItemType Directory -Force $targetPort | Out-Null
foreach ($file in Get-ChildItem -LiteralPath $sourcePort -File | Where-Object { $_.Name -ne 'README.md' }) {
    $destination = Join-Path $targetPort $file.Name
    Copy-Item -LiteralPath $file.FullName -Destination $destination -Force
    if ((Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash) { throw "SHA256 校验失败：$($file.Name)" }
}
$dataSource = Join-Path $sourcePort $Port
$dataTarget = Join-Path $targetPort $Port
New-Item -ItemType Directory -Force (Join-Path $dataTarget 'gamedata') | Out-Null
Get-ChildItem -LiteralPath $dataSource -Recurse -File | ForEach-Object {
    $relative = $_.FullName.Substring($dataSource.Length).TrimStart('\')
    $destination = Join-Path $dataTarget $relative
    New-Item -ItemType Directory -Force (Split-Path -Parent $destination) | Out-Null
    Copy-Item -LiteralPath $_.FullName -Destination $destination -Force
    if ((Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $destination -Algorithm SHA256).Hash) { throw "SHA256 校验失败：$relative" }
}
$pckName = "$Port.pck"
$pckPath = Join-Path (Join-Path $dataTarget 'gamedata') $pckName
$temporaryPck = Join-Path $env:TEMP "$Port-install.pck"
& (Join-Path $PSScriptRoot 'extract_pck.ps1') -Zip $Zip -Out $temporaryPck
Copy-Item -LiteralPath $temporaryPck -Destination $pckPath -Force
if ((Get-FileHash -LiteralPath $temporaryPck -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $pckPath -Algorithm SHA256).Hash) { throw "SHA256 校验失败：$pckName" }

$artDirectory = Join-Path $root "out\art\$Port"
$artFiles = @()
foreach ($artName in @('cover', 'screenshot')) {
    $artFile = Get-ChildItem -LiteralPath $artDirectory -File -ErrorAction SilentlyContinue | Where-Object { $_.BaseName -eq $artName } | Sort-Object @{ Expression = { if ($_.Extension -eq '.png') { 0 } else { 1 } } }, Name | Select-Object -First 1
    if ($artFile) { $artFiles += $artFile }
    else { Write-Output "提示：未找到 $artName 美术文件，可运行 tools/fetch_art.ps1 -Port $Port 下载。" }
}
foreach ($artFile in $artFiles) {
    $artTarget = Join-Path $dataTarget $artFile.Name
    Copy-Item -LiteralPath $artFile.FullName -Destination $artTarget -Force
    if ((Get-FileHash -LiteralPath $artFile.FullName -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $artTarget -Algorithm SHA256).Hash) { throw "SHA256 校验失败：$($artFile.Name)" }
    Write-Output "已复制并校验美术：$artTarget"
    if ($WithImgs -and $artFile.BaseName -eq 'cover' -and $artFile.Extension -eq '.png') {
        $scriptFile = Get-ChildItem -LiteralPath $sourcePort -File -Filter '*.sh' | Select-Object -First 1
        $imagesDirectory = Join-Path $targetPort 'Imgs'
        New-Item -ItemType Directory -Force $imagesDirectory | Out-Null
        $menuImage = Join-Path $imagesDirectory ($scriptFile.BaseName + '.png')
        Copy-Item -LiteralPath $artFile.FullName -Destination $menuImage -Force
        if ((Get-FileHash -LiteralPath $artFile.FullName -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $menuImage -Algorithm SHA256).Hash) { throw "SHA256 校验失败：$menuImage" }
        Write-Output "已复制并校验 PortMaster 菜单图：$menuImage"
    }
}
Write-Output "已安装到 $targetPort"
