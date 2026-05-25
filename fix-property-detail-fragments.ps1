$project = "C:\Users\Nikhil\Desktop\WebsiteBuild01\real-estate-app"
$file = "$project\app\property\[id]\page.tsx"
$backupDir = "$project\debug-output\backups"

New-Item -ItemType Directory -Path $backupDir -Force | Out-Null

$timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
Copy-Item -LiteralPath $file "$backupDir\property-id-page.before-fragment-fix-$timestamp.tsx" -Force

$content = Get-Content -LiteralPath $file -Raw

# Fix return blocks where PublicAIShell opened a fragment but the fragment was not closed.
$content = [regex]::Replace(
  $content,
  '(?m)^      </main>\r?\n    \);',
  "      </main>`r`n    </>`r`n  );"
)

$content = [regex]::Replace(
  $content,
  '(?m)^    </main>\r?\n  \);',
  "      </main>`r`n    </>`r`n  );"
)

# Guard against accidental duplicate fragment closings.
$content = $content.Replace("</main>`r`n    </>`r`n    </>`r`n  );", "</main>`r`n    </>`r`n  );")
$content = $content.Replace("</main>`n    </>`n    </>`n  );", "</main>`n    </>`n  );")

Set-Content -LiteralPath $file -Value $content -Encoding UTF8

Write-Host ""
Write-Host "Property detail fragment fix complete."
Write-Host "Updated:"
Write-Host $file
Write-Host ""
Write-Host "Backup saved in:"
Write-Host $backupDir