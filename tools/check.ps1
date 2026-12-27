$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$shell = 'D:\Program Files\w64devkit\bin\sh.exe'
$requiredPaths = @(
    'README.md', 'docs\TESTING.md', 'tools\extract_pck.ps1', 'tools\install_to_card.ps1',
    'tools\get_runtime.ps1', 'tools\setup_runtime_card.ps1', 'tools\fetch_art.ps1', 'tools\device\PM_install_runtime.sh', 'tools\build_zip.ps1', '.gitignore'
)
foreach ($port in @('sproutvalley', 'kazura')) {
    $display = if ($port -eq 'sproutvalley') { 'Sprout Valley' } else { 'Kazura' }
    $requiredPaths += "ports\$port\README.md"
    $requiredPaths += "ports\$port\$display.sh", "ports\$port\$port\port.json", "ports\$port\$port\gameinfo.xml", "ports\$port\$port\$port.md", "ports\$port\$port\$port.gptk", "ports\$port\$port\gamedata\README.txt"
}
foreach ($relativePath in $requiredPaths) { if (-not (Test-Path -LiteralPath (Join-Path $root $relativePath))) { throw "交付文件缺失：$relativePath" } }
Write-Output "通过：$($requiredPaths.Count) 项交付路径存在"
if (-not (Test-Path -LiteralPath $shell)) { throw "未找到 sh.exe：$shell" }
$shellFiles = Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.sh'
foreach ($file in $shellFiles) {
    $bytes = [IO.File]::ReadAllBytes($file.FullName)
    if ([Array]::IndexOf($bytes, [byte]13) -ge 0) { throw "发现 CR 换行：$($file.FullName)" }
    & $shell -n $file.FullName
    if ($LASTEXITCODE -ne 0) { throw "sh -n 失败：$($file.FullName)" }
}
Write-Output "通过：$($shellFiles.Count) 个 shell 脚本 LF 且语法有效"

$jsonFiles = Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.json'
foreach ($file in $jsonFiles) { Get-Content -Raw -LiteralPath $file.FullName | ConvertFrom-Json | Out-Null }
foreach ($port in @('sproutvalley', 'kazura')) {
    $metadata = Get-Content -Raw -LiteralPath (Join-Path $root "ports\$port\$port\port.json") | ConvertFrom-Json
    if ($metadata.attr.availability -ne 'full' -or $metadata.attr.rtr -ne $false -or $metadata.attr.runtime -notcontains 'godot_4.7.1.squashfs' -or $metadata.attr.inst -notmatch '(?i)pck') { throw "port.json 字段错误：$port" }
}
$kazuraMetadata = Get-Content -Raw -LiteralPath (Join-Path $root 'ports\kazura\kazura\port.json') | ConvertFrom-Json
if ($kazuraMetadata.attr.store[0].gameurl -ne 'https://zefrost.itch.io/kazura' -or $kazuraMetadata.attr.store[0].developerurl -ne 'https://zefrost.itch.io/') { throw 'Kazura 商店信息错误。' }
Write-Output "通过：$($jsonFiles.Count) 个 JSON 可解析"

$xmlFiles = Get-ChildItem -LiteralPath (Join-Path $root 'ports') -Recurse -File -Filter '*.xml'
foreach ($file in $xmlFiles) { [xml](Get-Content -Raw -LiteralPath $file.FullName) | Out-Null }
Write-Output "通过：$($xmlFiles.Count) 个 XML 可解析"

$forbidden = Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.FullName -notmatch '[\\/](dist|out)[\\/]' -and $_.Extension -in @('.pck', '.zip', '.x86_64', '.exe', '.apk', '.png') }
if ($forbidden) { throw "仓库发现禁止的二进制或美术文件：$($forbidden.FullName -join ', ')" }
$customConfigs = Get-ChildItem -LiteralPath $root -Recurse -File -Filter 'custom.gptk'
if ($customConfigs) { throw "仓库不能包含用户自定义配置：$($customConfigs.FullName -join ', ')" }
$textFiles = Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object { $_.Extension -in @('.ps1', '.sh', '.md', '.json', '.xml', '.txt', '.gptk', '.gitignore') }
$tokenMarker = 'github' + '_pat_'
foreach ($file in $textFiles) { if ((Get-Content -Raw -LiteralPath $file.FullName).Contains($tokenMarker)) { throw "发现疑似令牌字样：$($file.FullName)" } }
Write-Output '通过：未发现禁止文件或疑似令牌字样'

$temporaryDirectory = Join-Path $env:TEMP 'yh-PointManger-pck-check'
New-Item -ItemType Directory -Force $temporaryDirectory | Out-Null
foreach ($testCase in @(
    @{ Id = 'sproutvalley'; Zip = 'D:\data\生活\games\SproutValley-Linux.zip'; Size = 133196604L },
    @{ Id = 'kazura'; Zip = 'D:\data\生活\games\kazura_linux.zip'; Size = 96823452L }
)) {
    if (-not (Test-Path -LiteralPath $testCase.Zip)) { throw "找不到验收用 Linux ZIP：$($testCase.Zip)" }
    $outputPath = Join-Path $temporaryDirectory "$($testCase.Id).pck"
    & (Join-Path $PSScriptRoot 'extract_pck.ps1') -Zip $testCase.Zip -Out $outputPath
    if (-not (Test-Path -LiteralPath $outputPath)) { throw "PCK 未生成：$outputPath" }
    if ((Get-Item -LiteralPath $outputPath).Length -ne $testCase.Size) { throw "PCK 大小校验失败：$($testCase.Id)" }
    $stream = [IO.File]::OpenRead($outputPath)
    try {
        $header = [byte[]]::new(8)
        if ($stream.Read($header, 0, 8) -ne 8) { throw "PCK 头部过短：$outputPath" }
        if ([Text.Encoding]::ASCII.GetString($header, 0, 4) -ne 'GDPC' -or [BitConverter]::ToUInt32($header, 4) -ne 4) { throw "PCK 头部校验失败：$outputPath" }
    }
    finally { $stream.Dispose() }
    Write-Output "通过：$($testCase.Id) PCK 封装、GDPC 头部和 format 4"
}

& (Join-Path $PSScriptRoot 'build_zip.ps1')
if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw 'build_zip.ps1 执行失败。' }
Add-Type -AssemblyName System.IO.Compression.FileSystem
foreach ($port in @('sproutvalley', 'kazura')) {
    $archiveName = (Get-Content -Raw -LiteralPath (Join-Path $root "ports\$port\$port\port.json") | ConvertFrom-Json).name
    $archive = [IO.Compression.ZipFile]::OpenRead((Join-Path $root "dist\$archiveName"))
    try {
        if ($archive.Entries | Where-Object { [IO.Path]::GetFileName($_.FullName) -ieq 'README.md' }) { throw "port ZIP 包含 README.md：$archiveName" }
    }
    finally { $archive.Dispose() }
}
Write-Output '通过：port ZIP 不包含 README.md'

$installCard = Join-Path $env:TEMP 'yh-PointManger-readme-copy-check'
foreach ($testCase in @(
    @{ Id = 'sproutvalley'; Zip = 'D:\data\生活\games\SproutValley-Linux.zip' },
    @{ Id = 'kazura'; Zip = 'D:\data\生活\games\kazura_linux.zip' }
)) {
    $customConfig = Join-Path (Join-Path $installCard "Roms\PORTS\$($testCase.Id)") 'custom.gptk'
    New-Item -ItemType Directory -Force (Split-Path -Parent $customConfig) | Out-Null
    [IO.File]::WriteAllText($customConfig, 'keep-user-custom-config', [Text.UTF8Encoding]::new($false))
    & (Join-Path $PSScriptRoot 'install_to_card.ps1') -Card $installCard -Port $testCase.Id -Zip $testCase.Zip
    if ([IO.File]::ReadAllText($customConfig) -ne 'keep-user-custom-config') { throw "install_to_card.ps1 覆盖了 custom.gptk：$($testCase.Id)" }
    $installedFiles = Get-ChildItem -LiteralPath (Join-Path $installCard 'Roms\PORTS') -Recurse -File
    if ($installedFiles | Where-Object { $_.Name -ieq 'README.md' }) { throw "install_to_card.ps1 复制了 README.md：$($testCase.Id)" }
}
Write-Output '通过：install_to_card.ps1 复制结果不包含 README.md'
