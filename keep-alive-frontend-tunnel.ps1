# keep-alive-frontend-tunnel.ps1
while ($true) {
    Write-Host "Starting frontend localtunnel on port 22474..." -ForegroundColor Green
    npx localtunnel --port 22474 --subdomain app-squad-frontend-prince
    Write-Host "Tunnel connection lost. Reconnecting in 5 seconds..." -ForegroundColor Yellow
    Start-Sleep -Seconds 5
}
