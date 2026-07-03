# build-app.ps1
$envFile = Join-Path $PSScriptRoot ".env"

if (Test-Path $envFile) {
    Write-Host "Loading environment variables from .env file..." -ForegroundColor Cyan
    Get-Content $envFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#")) {
            $key, $val = $line -split '=', 2
            if ($key -and $val) {
                [System.Environment]::SetEnvironmentVariable($key.Trim(), $val.Trim(), [System.EnvironmentVariableTarget]::Process)
            }
        }
    }
}

$env:PORT = "22474"
$env:BASE_PATH = "/"
Write-Host "Building App Squad Frontend..." -ForegroundColor Green
npx pnpm --filter @workspace/app-squad run build
