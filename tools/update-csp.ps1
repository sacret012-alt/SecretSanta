# Recomputes the sha256 of the inline <script> in index.html and writes it into the CSP meta tag.
# Run after any edit to the script:  powershell -File tools\update-csp.ps1
$path = Join-Path $PSScriptRoot '..\index.html'
$html = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8)
$m = [regex]::Match($html, '<script>([\s\S]*?)</script>')
if (-not $m.Success) { throw 'inline script not found' }
$bytes = [Text.Encoding]::UTF8.GetBytes($m.Groups[1].Value)
$hash = [Convert]::ToBase64String([Security.Cryptography.SHA256]::Create().ComputeHash($bytes))
$html = [regex]::Replace($html, "script-src '[^']*'", "script-src 'sha256-$hash'")
[IO.File]::WriteAllText($path, $html, (New-Object Text.UTF8Encoding($false)))
"CSP script hash: sha256-$hash"
