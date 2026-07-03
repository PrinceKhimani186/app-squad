# run-dev.ps1
# PowerShell script to run the workspace projects locally on Windows.

$envFile = Join-Path $PSScriptRoot ".env"

# 1. Load .env file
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
} else {
    Write-Host ".env file not found. Creating a default one..." -ForegroundColor Yellow
    # Create default .env content
    $defaultEnv = @"
# Database Settings
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/postgres

# Replit/Application Secrets
MONDAY_API_TOKEN=eyJhbGciOiJIUzI1NiJ9.eyJ0aWQiOjY3MzYyODg1MywiYWFpIjoxMSwidWlkIjoxMDU2MDY1MDcsImlhZCI6IjIwMjYtMDYtMjJUMDg6MzA6MDYuMTc0WiIsInBlciI6Im1lOndyaXRlIiwiYWN0aWQiOjM1NTU2NTAyLCJyZ24iOiJ1c2UxIn0.RmmObbUicQeE7wRoFkEjP2XbbYF1itVBxowWn5F5WJc
STRIPE_WEBHOOK_SECRET=whsec_I63yeVDtyIooFqtOLpl497A55zFF6Q8G
SUPABASE_URL=https://bcqwwlrjuencltnrtboa.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJjcXd3bHJqdWVuY2x0bnJ0Ym9hIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODIzNTA4NDUsImV4cCI6MjA5NzkyNjg0NX0.TbZA4vtTTKFKLMUGa42NDgBMyikdVckuMTjkBQyNsCA
SUPABASE_SERVICE_ROLE_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJjcXd3bHJqdWVuY2x0bnJ0Ym9hIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImlhdCI6MTc4MjM1MDg0NSwiZXhwIjoyMDk3OTI2ODQ1fQ.o4CUfN2a-dKu_Nv-NEKTkI6HE4XowMqyQeT3OkIyFnk

MONDAY_BOARD_ID=18417329698
STRIPE_PRICE_ESSENTIALS=price_1Tl0WKJJdy0crHI8giQjX2R7
STRIPE_PRICE_ACCELERATOR=price_1Tl0VeJJdy0crHI8n4KxTjt5
STRIPE_PRICE_EMPIRE=price_1Tl0VDJJdy0crHI8pJhAM8Md
STRIPE_SECRET_KEY=sk_test_51RcEhlJJdy0crHI8Q2kq88XlzWFkYUJEKNLNxbdtrw8GPvNCcshrLRCZAtkLL6nUPxqv9keK5YEpzENhB4qyiKBi00wRyJhiQv
"@
    Set-Content -Path $envFile -Value $defaultEnv
    $env:DATABASE_URL="postgresql://postgres:postgres@localhost:5432/postgres"
}

# 2. Check Database URL and verify password
$dbUrl = $env:DATABASE_URL
Write-Host "Verifying database connection..." -ForegroundColor Cyan

# Test database connection with node script
$testScript = @"
import('pg').then(({ default: pg }) => {
    const { Client } = pg;
    const c = new Client('$dbUrl');
    c.connect().then(() => {
        console.log('OK');
        process.exit(0);
    }).catch(e => {
        console.error(e.message);
        process.exit(1);
    })
})
"@
$tempScriptPath = Join-Path $PSScriptRoot "lib/db/test-db-conn.mjs"
Set-Content -Path $tempScriptPath -Value $testScript

$testResult = node $tempScriptPath 2>&1
Remove-Item $tempScriptPath -ErrorAction SilentlyContinue

if ($LASTEXITCODE -ne 0) {
    Write-Host "Database connection failed: $testResult" -ForegroundColor Red
    if ($testResult -like "*password authentication failed*") {
        Write-Host "Please enter the PostgreSQL password for user 'postgres':" -ForegroundColor Yellow
        $password = Read-Host -AsSecureString
        # Convert password to plain text
        $bstr = [System.Runtime.InteropServices.Marshal]::SecureStringToBSTR($password)
        $plainPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
        
        # Re-build DATABASE_URL
        $dbUrl = "postgresql://postgres:$plainPassword@localhost:5432/postgres"
        $env:DATABASE_URL = $dbUrl
        
        # Update .env file
        $content = Get-Content $envFile
        $newContent = $content | ForEach-Object {
            if ($_.StartsWith("DATABASE_URL=")) {
                "DATABASE_URL=$dbUrl"
            } else {
                $_
            }
        }
        Set-Content -Path $envFile -Value $newContent
        Write-Host "Updated .env file with the new password." -ForegroundColor Green
    } else {
        Write-Host "Please make sure PostgreSQL is running locally on port 5432 and the connection string is correct in .env." -ForegroundColor Yellow
    }
} else {
    Write-Host "Database connection successful!" -ForegroundColor Green
}

# 3. Apply DB Migrations
Write-Host "Syncing database schema (drizzle-kit push)..." -ForegroundColor Cyan
npx pnpm --filter @workspace/db run push

if ($LASTEXITCODE -ne 0) {
    Write-Host "`nWarning: Database schema synchronization (drizzle-kit push) failed." -ForegroundColor Red
    $confirm = Read-Host "Would you like to start the dev servers anyway? (Y/N)"
    if ($confirm.Trim().ToUpper() -ne "Y") {
        Write-Host "Exiting." -ForegroundColor Yellow
        exit 1
    }
}

# 4. Display Menu to the user
Write-Host "`n==========================================" -ForegroundColor Magenta
Write-Host "        WORKSPACE DEVELOPER DEV SERVER" -ForegroundColor Magenta
Write-Host "==========================================" -ForegroundColor Magenta
Write-Host "Which app would you like to run?"
Write-Host "1) App Squad (Primary App) - Port 22474"
Write-Host "2) D&B AI Marketing - Port 20472"
Write-Host "3) Closer Presentation - Port 25380"
Write-Host "4) Mockup Sandbox - Port 8081"
Write-Host "5) Run ALL Apps"
Write-Host "6) Run API Server ONLY - Port 8080"
Write-Host "==========================================" -ForegroundColor Magenta

$choice = Read-Host "Select an option (1-6)"

# Define commands and ports
$apiPort = "8080"
$apiServerCommand = "`$env:PORT='$apiPort'; `$env:DATABASE_URL='$env:DATABASE_URL'; `$env:SUPABASE_URL='$env:SUPABASE_URL'; `$env:SUPABASE_ANON_KEY='$env:SUPABASE_ANON_KEY'; `$env:SUPABASE_SERVICE_ROLE_KEY='$env:SUPABASE_SERVICE_ROLE_KEY'; `$env:MONDAY_API_TOKEN='$env:MONDAY_API_TOKEN'; `$env:STRIPE_SECRET_KEY='$env:STRIPE_SECRET_KEY'; `$env:STRIPE_WEBHOOK_SECRET='$env:STRIPE_WEBHOOK_SECRET'; npx pnpm --filter @workspace/api-server run dev"

# Start the API server in a separate window if we didn't select "API Server ONLY" (option 6 runs it in current window, or we can also run in new window)
if ($choice -ne "6") {
    Write-Host "Starting API Server on port $apiPort in a new window..." -ForegroundColor Green
    Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; $apiServerCommand"
    Start-Sleep -Seconds 2
}

switch ($choice) {
    "1" {
        $port = "22474"
        Write-Host "Starting App Squad on http://localhost:$port..." -ForegroundColor Green
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='$port'; `$env:BASE_PATH='/'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/app-squad run dev"
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:$port"
    }
    "2" {
        $port = "20472"
        Write-Host "Starting D&B AI Marketing on http://localhost:$port/db-ai-marketing/..." -ForegroundColor Green
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='$port'; `$env:BASE_PATH='/db-ai-marketing/'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/db-ai-marketing run dev"
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:$port/db-ai-marketing/"
    }
    "3" {
        $port = "25380"
        Write-Host "Starting Closer Presentation on http://localhost:$port/closer-presentation/..." -ForegroundColor Green
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='$port'; `$env:BASE_PATH='/closer-presentation/'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/closer-presentation run dev"
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:$port/closer-presentation/"
    }
    "4" {
        $port = "8081"
        Write-Host "Starting Mockup Sandbox on http://localhost:$port/__mockup..." -ForegroundColor Green
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='$port'; `$env:BASE_PATH='/__mockup'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/mockup-sandbox run dev"
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:$port/__mockup"
    }
    "5" {
        Write-Host "Starting ALL apps in separate windows..." -ForegroundColor Green
        
        # Start App Squad
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='22474'; `$env:BASE_PATH='/'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/app-squad run dev"
        
        # Start D&B AI Marketing
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='20472'; `$env:BASE_PATH='/db-ai-marketing/'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/db-ai-marketing run dev"
        
        # Start Closer Presentation
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='25380'; `$env:BASE_PATH='/closer-presentation/'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/closer-presentation run dev"
        
        # Start Mockup Sandbox
        Start-Process PowerShell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot'; `$env:PORT='8081'; `$env:BASE_PATH='/__mockup'; `$env:API_SERVER_PORT='$apiPort'; npx pnpm --filter @workspace/mockup-sandbox run dev"
        
        Start-Sleep -Seconds 2
        Write-Host "`nAll servers started! Access them at:" -ForegroundColor Yellow
        Write-Host "- App Squad (Primary): http://localhost:22474/" -ForegroundColor Green
        Write-Host "- D&B AI Marketing: http://localhost:20472/db-ai-marketing/" -ForegroundColor Green
        Write-Host "- Closer Presentation: http://localhost:25380/closer-presentation/" -ForegroundColor Green
        Write-Host "- Mockup Sandbox: http://localhost:8081/__mockup" -ForegroundColor Green
        
        Start-Sleep -Seconds 1
        Start-Process "http://localhost:22474/"
    }
    "6" {
        Write-Host "Starting API Server in the current window..." -ForegroundColor Green
        Invoke-Expression $apiServerCommand
    }
    default {
        Write-Host "Invalid option. Exiting." -ForegroundColor Red
    }
}
