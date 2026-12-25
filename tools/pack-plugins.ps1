# Package plugins from a directory into individual ZIP files and generate plugins-index.json
# for the independent Starway-air/WindowBridge-Plugins repository.
[CmdletBinding()]
param(
    [string]$SourceDir = '',
    [string]$OutDir = '',
    [string]$BaseUrl = 'https://github.com/Starway-air/WindowBridge-Plugins/releases/latest/download'
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
if (-not $SourceDir) { $SourceDir = Join-Path $PSScriptRoot '..\plugins' }
if (-not $OutDir) { $OutDir = Join-Path $PSScriptRoot '..\dist\plugins' }

$srcRoot = (Resolve-Path -LiteralPath $SourceDir).Path
if (Test-Path -LiteralPath $OutDir) {
    Remove-Item -LiteralPath $OutDir -Recurse -Force
}
[void][IO.Directory]::CreateDirectory($OutDir)
$outRoot = (Resolve-Path -LiteralPath $OutDir).Path
$base = $BaseUrl.TrimEnd('/')

function Copy-CleanPlugin([string]$From, [string]$To) {
    [void][IO.Directory]::CreateDirectory($To)
    foreach ($item in Get-ChildItem -LiteralPath $From -Force) {
        if ($item.PSIsContainer) {
            Copy-CleanPlugin $item.FullName (Join-Path $To $item.Name)
        } elseif ($item.Name -notlike 'test-*.ps1') {
            Copy-Item -LiteralPath $item.FullName -Destination $To -Force
        }
    }
}

function ConvertTo-ArrayField($Value) {
    if ($null -eq $Value) { return ,([object[]]@()) }
    return ,([object[]]@($Value))
}

$entries = @()
foreach ($dir in Get-ChildItem -LiteralPath $srcRoot -Directory | Sort-Object Name) {
    $manifestPath = Join-Path $dir.FullName 'manifest.json'
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
        continue
    }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if (-not $manifest.id -or -not $manifest.name) {
        throw "插件清单缺少 id 或 name：$manifestPath"
    }
    if ($manifest.id -notmatch '^[A-Za-z0-9_-]+$') {
        throw "插件 ID 非法：$($manifest.id)"
    }
    $version = if ($manifest.version) { [string]$manifest.version } else { '1.0.0' }
    $zipName = "$($manifest.id)-$version.zip"
    $zipPath = Join-Path $outRoot $zipName
    $stage = Join-Path ([IO.Path]::GetTempPath()) ("wb-pack-" + [Guid]::NewGuid().ToString('N'))
    try {
        Copy-CleanPlugin $dir.FullName $stage
        [IO.Compression.ZipFile]::CreateFromDirectory($stage, $zipPath, [IO.Compression.CompressionLevel]::Optimal, $false)
    } finally {
        if (Test-Path -LiteralPath $stage) {
            Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
    $file = Get-Item -LiteralPath $zipPath
    $sha = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $entries += [ordered]@{
        id = [string]$manifest.id
        name = [string]$manifest.name
        version = $version
        description = if ($manifest.description) { [string]$manifest.description } else { '' }
        author = if ($manifest.author) { [string]$manifest.author } else { 'WindowBridge' }
        category = if ($manifest.category) { [string]$manifest.category } else { '效率' }
        tags = ConvertTo-ArrayField $manifest.tags
        permissions = ConvertTo-ArrayField $manifest.permissions
        min_app_version = if ($manifest.min_app_version) { [string]$manifest.min_app_version } else { $null }
        homepage = if ($manifest.homepage) { [string]$manifest.homepage } else { 'https://github.com/Starway-air/WindowBridge-Plugins' }
        package_url = "$base/$zipName"
        sha256 = $sha
        size = $file.Length
    }
}

$index = [ordered]@{
    schema_version = 1
    updated_at = [DateTime]::UtcNow.ToString('yyyy-MM-ddTHH:mm:ssZ')
    plugins = ConvertTo-ArrayField $entries
}
$indexJson = $index | ConvertTo-Json -Depth 8
$indexPath = Join-Path $outRoot 'plugins-index.json'
[IO.File]::WriteAllText($indexPath, $indexJson, [Text.UTF8Encoding]::new($false))
Write-Output "已打包 $($entries.Count) 个插件 -> $indexPath"
Get-ChildItem -LiteralPath $outRoot -File | Select-Object Name, Length
