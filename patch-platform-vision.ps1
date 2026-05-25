$path = "data\adminExpansion.ts"

$content = Get-Content $path -Raw

$content = $content.Replace("// CRITICAL_CAT_PLATFORM_VISION_START", "// PLATFORM_VISION_START")
$content = $content.Replace("// CRITICAL_CAT_PLATFORM_VISION_END", "// PLATFORM_VISION_END")

Set-Content -Path $path -Value $content -Encoding UTF8





Write-Host "Patch complete."