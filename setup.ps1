# Downloads the Alef Hebrew font (OFL 1.1) for the Watch Siddur app.
# Run once before building with the Connect IQ SDK.
#
# Usage (from the project root):
#   powershell -ExecutionPolicy Bypass -File setup.ps1

$fontDir  = "resources\fonts"
$fontFile = "$fontDir\Alef-Regular.ttf"
$fontUrl  = "https://fonts.gstatic.com/s/alef/v21/FeVQS0BTqb2e.ttf"

if (Test-Path $fontFile) {
    Write-Host "Font already present: $fontFile"
    exit 0
}

Write-Host "Downloading Alef Hebrew font (OFL 1.1)..."

try {
    # Use TLS 1.2 — required by fonts.gstatic.com
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Invoke-WebRequest -Uri $fontUrl -OutFile $fontFile -UseBasicParsing
    Write-Host "Font saved to $fontFile"
} catch {
    Write-Host "Download failed: $_"
    Write-Host ""
    Write-Host "Manual alternative:"
    Write-Host "  1. Open https://fonts.google.com/specimen/Alef in your browser"
    Write-Host "  2. Click 'Get font' then 'Download all'"
    Write-Host "  3. Unzip and copy Alef-Regular.ttf into $fontDir\"
    exit 1
}

Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open the project in Eclipse with the Connect IQ SDK plugin, OR"
Write-Host "  2. Use the CLI: connectiq build monkey.jungle"
Write-Host "  3. Load the .prg onto your watch via Garmin Express"
