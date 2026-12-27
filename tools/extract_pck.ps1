param(
    [Parameter(Mandatory = $true)][string]$Zip,
    [Parameter(Mandatory = $true)][string]$Out
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $Zip).Path)
try {
    $entry = $archive.Entries | Where-Object { $_.Name -match '\.x86_64$' } | Select-Object -First 1
    if ($null -eq $entry) { throw 'ZIP 中未找到 Linux .x86_64 文件。' }
    $inputStream = [IO.MemoryStream]::new()
    $entryStream = $entry.Open()
    try {
        $entryStream.CopyTo($inputStream)
        $entryStream.Dispose()
        if ($inputStream.Length -lt 32) { throw 'Linux 文件过短，无法包含 PCK。' }
        [void]$inputStream.Seek(-12, [IO.SeekOrigin]::End)
        $footer = [byte[]]::new(12)
        if ($inputStream.Read($footer, 0, 12) -ne 12) { throw '无法读取文件尾部 PCK 信息。' }
        $pckSize = [BitConverter]::ToUInt64($footer, 0)
        if ([Text.Encoding]::ASCII.GetString($footer, 8, 4) -ne 'GDPC') { throw '文件尾部没有 GDPC 魔数。' }
        $pckStart = $inputStream.Length - 12 - [long]$pckSize
        if ($pckSize -lt 16 -or $pckStart -lt 0) { throw '文件尾部记录的 PCK 大小无效。' }
        [void]$inputStream.Seek($pckStart, [IO.SeekOrigin]::Begin)
        $header = [byte[]]::new(20)
        if ($inputStream.Read($header, 0, 20) -ne 20) { throw '无法读取 PCK 头部。' }
        if ([Text.Encoding]::ASCII.GetString($header, 0, 4) -ne 'GDPC') { throw 'PCK 起点没有 GDPC 魔数。' }
        $format = [BitConverter]::ToUInt32($header, 4)
        if ($format -ne 4) { throw "不支持的 PCK format $format，预期为 4。" }
        $engineMajor = [BitConverter]::ToUInt32($header, 8)
        $engineMinor = [BitConverter]::ToUInt32($header, 12)
        $enginePatch = [BitConverter]::ToUInt32($header, 16)
        Write-Output "PCK 引擎版本：$engineMajor.$engineMinor.$enginePatch"
        $outputPath = [IO.Path]::GetFullPath($Out)
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($outputPath)) | Out-Null
        $outputStream = [IO.File]::Create($outputPath)
        try {
            [void]$inputStream.Seek($pckStart, [IO.SeekOrigin]::Begin)
            $buffer = [byte[]]::new(1048576)
            $remaining = [long]$pckSize
            while ($remaining -gt 0) {
                $bytesToRead = [int][Math]::Min($buffer.Length, $remaining)
                $bytesRead = $inputStream.Read($buffer, 0, $bytesToRead)
                if ($bytesRead -le 0) { throw 'PCK 数据提前结束。' }
                $outputStream.Write($buffer, 0, $bytesRead)
                $remaining -= $bytesRead
            }
        }
        finally { $outputStream.Dispose() }
        Write-Output "已写出 PCK：$outputPath（$pckSize 字节）"
    }
    finally { $inputStream.Dispose(); $entryStream.Dispose() }
}
finally { $archive.Dispose() }
