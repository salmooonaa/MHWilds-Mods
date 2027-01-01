# Validate the actual bundled face with WPF, without installing a Windows font.
[CmdletBinding()]
param([string]$Root = (Split-Path -Parent $PSScriptRoot))

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore
$fontName = 'NotoSansSC-Regular.otf'
$reference = Join-Path $Root "refs/official/NotoSansSC/$fontName"
$digest = (Get-FileHash -LiteralPath $reference -Algorithm SHA256).Hash
$mods = @(Get-ChildItem -LiteralPath (Join-Path $Root 'mods') -Directory -Filter 'MHWilds_*')
if ($mods.Count -ne 4) { throw 'Expected four independent source directories.' }
$all = [System.Collections.Generic.HashSet[int]]::new()
foreach ($folder in $mods) {
    $name = $folder.Name
    $source = Join-Path $folder.FullName "reframework/autorun/$name.lua"
    $path = Join-Path $folder.FullName "reframework/fonts/$name/$fontName"
    if ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $digest) {
        throw "Different font in $name"
    }
    $face = [System.Windows.Media.GlyphTypeface]::new([uri]::new($path))
    $map = $face.CharacterToGlyphMap
    $widths = $face.AdvanceWidths
    $text = [IO.File]::ReadAllText($source, [System.Text.UTF8Encoding]::new($false,$true))
    $chars = [System.Collections.Generic.HashSet[int]]::new()
    $count = 0
    for ($i = 0; $i -lt $text.Length; ++$i) {
        $cp = [char]::ConvertToUtf32($text, $i)
        if ($cp -gt 65535) { ++$i }
        if ($cp -le 32 -or -not $chars.Add($cp)) { continue }
        [void]$all.Add($cp)
        if ($cp -ge 0x4e00 -and $cp -le 0x9fff) { ++$count }
        if (-not $map.ContainsKey($cp)) {
            throw ('{0} missing U+{1:X4}' -f $name, $cp)
        }
        $glyph = $map[$cp]
        if ($glyph -eq 0 -or $widths[$glyph] -le 0) {
            throw ('{0} invalid glyph for U+{1:X4}' -f $name, $cp)
        }
        if (-not [char]::IsWhiteSpace([char]::ConvertFromUtf32($cp),0) -and
            $face.GetGlyphOutline($glyph,18,18).Bounds.IsEmpty) {
            throw ('{0} empty outline for U+{1:X4}' -f $name, $cp)
        }
    }
    if ($count -lt 10) { throw "No Chinese UI found in $name" }
    Write-Output "$name  codepoints=$($chars.Count)  CJK=$count  missing=0"
}
Write-Output "Total distinct codepoints=$($all.Count)"
