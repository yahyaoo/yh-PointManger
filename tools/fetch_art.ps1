param(
    [Parameter(Mandatory = $true)][ValidateSet('sproutvalley', 'kazura')][string]$Port,
    [string]$Out,
    [string]$Proxy,
    [string]$PageFile
)

$ErrorActionPreference = 'Stop'

function Get-HtmlAttribute {
    param([string]$Tag, [string]$AttributeName)

    $attributePattern = '(?i)(?:^|\s)' + [regex]::Escape($AttributeName) + '\s*=\s*(?:"(?<double>[^"]*)"|''(?<single>[^'']*)''|(?<plain>[^\s>]+))'
    $match = [regex]::Match($Tag, $attributePattern)
    if (-not $match.Success) { return $null }
    foreach ($groupName in @('double', 'single', 'plain')) {
        if ($match.Groups[$groupName].Success) { return [Net.WebUtility]::HtmlDecode($match.Groups[$groupName].Value) }
    }
    return $null
}

function Get-PageArtLinks {
    param([string]$Html)

    $coverLink = $null
    foreach ($tagMatch in [regex]::Matches($Html, '<meta\b[^>]*>', [Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
        $tag = $tagMatch.Value
        $propertyName = Get-HtmlAttribute -Tag $tag -AttributeName 'property'
        $nameValue = Get-HtmlAttribute -Tag $tag -AttributeName 'name'
        if ($propertyName -eq 'og:image') { $coverLink = Get-HtmlAttribute -Tag $tag -AttributeName 'content'; break }
        if (-not $coverLink -and $nameValue -eq 'twitter:image') { $coverLink = Get-HtmlAttribute -Tag $tag -AttributeName 'content' }
    }
    if (-not $coverLink) { throw '商店页面中未找到 og:image 或 twitter:image。' }

    $screenshotLink = $null
    $anchorPattern = '<a\b[^>]*\bdata-image_lightbox(?:\s*=\s*(?:"[^"]*"|''[^'']*''|[^\s>]+))?[^>]*>'
    foreach ($tagMatch in [regex]::Matches($Html, $anchorPattern, [Text.RegularExpressions.RegexOptions]::IgnoreCase)) {
        $candidate = Get-HtmlAttribute -Tag $tagMatch.Value -AttributeName 'href'
        if (-not $candidate) { continue }
        $decoded = [Net.WebUtility]::HtmlDecode($candidate)
        if ($decoded -match '(?i)\.png(?:[?#]|$)') { $screenshotLink = $decoded; break }
    }
    if (-not $screenshotLink) { throw '商店页面中未找到 data-image_lightbox PNG 截图。' }
    return [pscustomobject]@{ Cover = [Net.WebUtility]::HtmlDecode($coverLink); Screenshot = $screenshotLink }
}

function Get-ImageExtension {
    param([byte[]]$Bytes)

    if ($Bytes.Length -ge 8 -and $Bytes[0] -eq 137 -and $Bytes[1] -eq 80 -and $Bytes[2] -eq 78 -and $Bytes[3] -eq 71 -and $Bytes[4] -eq 13 -and $Bytes[5] -eq 10 -and $Bytes[6] -eq 26 -and $Bytes[7] -eq 10) { return '.png' }
    if ($Bytes.Length -ge 3 -and $Bytes[0] -eq 255 -and $Bytes[1] -eq 216 -and $Bytes[2] -eq 255) { return '.jpg' }
    if ($Bytes.Length -ge 6 -and [Text.Encoding]::ASCII.GetString($Bytes, 0, 3) -eq 'GIF') { return '.gif' }
    if ($Bytes.Length -ge 12 -and [Text.Encoding]::ASCII.GetString($Bytes, 0, 4) -eq 'RIFF' -and [Text.Encoding]::ASCII.GetString($Bytes, 8, 4) -eq 'WEBP') { return '.webp' }
    if ($Bytes.Length -ge 2 -and [Text.Encoding]::ASCII.GetString($Bytes, 0, 2) -eq 'BM') { return '.bmp' }
    throw '下载内容的文件头不是支持的 PNG、JPEG、GIF、WebP 或 BMP 图片。'
}

if ($PageFile) {
    if (-not (Test-Path -LiteralPath $PageFile -PathType Leaf)) { throw "离线页面文件不存在：$PageFile" }
    $pageHtml = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $PageFile).Path)
}
else {
    $slug = if ($Port -eq 'sproutvalley') { 'sprout-valley' } else { 'kazura' }
    $request = @{ Uri = "https://zefrost.itch.io/$slug"; TimeoutSec = 40; ErrorAction = 'Stop' }
    if ($Proxy) { $request.Proxy = $Proxy }
    $pageHtml = (Invoke-WebRequest @request).Content
}

$artLinks = Get-PageArtLinks -Html $pageHtml
if ($PageFile) {
    Write-Output "封面 URL：$($artLinks.Cover)"
    Write-Output "第一张静态 PNG 截图 URL：$($artLinks.Screenshot)"
    return
}

$root = Split-Path -Parent $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($Out)) { $Out = Join-Path $root "out\art\$Port" }
$outputDirectory = [IO.Path]::GetFullPath($Out)
New-Item -ItemType Directory -Force $outputDirectory | Out-Null
# 掌机屏幕只有 640x480，原图（例如 1920x1080）会让菜单读取变慢，统一缩小后存成 PNG。
Add-Type -AssemblyName System.Drawing
function Save-ScaledPng {
    param([byte[]]$Bytes, [string]$Path, [int]$MaxWidth, [int]$MaxHeight)

    $stream = [IO.MemoryStream]::new($Bytes)
    $source = [Drawing.Image]::FromStream($stream)
    try {
        $scale = [Math]::Min(1.0, [Math]::Min($MaxWidth / $source.Width, $MaxHeight / $source.Height))
        $width = [int][Math]::Max(1, [Math]::Round($source.Width * $scale))
        $height = [int][Math]::Max(1, [Math]::Round($source.Height * $scale))
        $bitmap = [Drawing.Bitmap]::new($width, $height)
        try {
            $graphics = [Drawing.Graphics]::FromImage($bitmap)
            try {
                $graphics.InterpolationMode = [Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
                $graphics.DrawImage($source, 0, 0, $width, $height)
            }
            finally { $graphics.Dispose() }
            $bitmap.Save($Path, [Drawing.Imaging.ImageFormat]::Png)
        }
        finally { $bitmap.Dispose() }
        return ('{0}x{1} -> {2}x{3}' -f $source.Width, $source.Height, $width, $height)
    }
    finally { $source.Dispose(); $stream.Dispose() }
}

$limits = @{ cover = @(512, 512); screenshot = @(640, 480) }
foreach ($artItem in @(@{ Name = 'cover'; Uri = $artLinks.Cover }, @{ Name = 'screenshot'; Uri = $artLinks.Screenshot })) {
    $downloadRequest = @{ Uri = $artItem.Uri; TimeoutSec = 40; ErrorAction = 'Stop' }
    if ($Proxy) { $downloadRequest.Proxy = $Proxy }
    $imageBytes = [byte[]](Invoke-WebRequest @downloadRequest).Content
    $extension = Get-ImageExtension -Bytes $imageBytes
    if ($artItem.Name -eq 'screenshot' -and $extension -eq '.gif') { throw '截图返回了 GIF，预期为静态 PNG。' }
    $outputPath = Join-Path $outputDirectory ($artItem.Name + '.png')
    $limit = $limits[$artItem.Name]
    $sizeChange = Save-ScaledPng -Bytes $imageBytes -Path $outputPath -MaxWidth $limit[0] -MaxHeight $limit[1]
    Write-Output ('已保存并校验图片：{0}（{1}，{2} 字节）' -f $outputPath, $sizeChange, (Get-Item -LiteralPath $outputPath).Length)
}