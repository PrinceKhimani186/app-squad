# keep-alive-tunnel.ps1
while ($true) {
    Write-Host "Starting localtunnel on subdomain 'app-squad-zoho-prince'..." -ForegroundColor Cyan
    npx localtunnel --port 8080 --subdomain app-squad-zoho-prince
    Write-Host "localtunnel exited, restarting in 3 seconds..." -ForegroundColor Yellow
    Start-Sleep -Seconds 3
}
