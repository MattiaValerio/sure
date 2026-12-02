param(
    [ValidateSet('Setup', 'Start', 'Stop', 'Logs', 'Test', 'Console')]
    [string]$Action = 'Start'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path $PSScriptRoot -Parent
$envPath = Join-Path $repoRoot '.env.development.local'
$composePath = Join-Path $repoRoot 'compose.dev.yml'
$watchPidPath = Join-Path $repoRoot 'tmp/local-compose-watch.pid'

if (-not (Test-Path -LiteralPath $envPath)) {
    $template = Get-Content (Join-Path $repoRoot '.env.development.local.example') -Raw
    $random = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $bytes = New-Object byte[] 64
    $random.GetBytes($bytes)
    $secret = [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
    $random.GetBytes($bytes)
    $password = [Convert]::ToBase64String($bytes).Substring(0, 24)
    $random.Dispose()
    $template.Replace('GENERATE_LOCAL_SECRET', $secret).Replace('GENERATE_LOCAL_PASSWORD', $password) |
        Set-Content -LiteralPath $envPath -Encoding utf8
}

if (-not $env:SURE_DEV_CA_FILE -and $env:NODE_EXTRA_CA_CERTS -and (Test-Path -LiteralPath $env:NODE_EXTRA_CA_CERTS)) {
    $env:SURE_DEV_CA_FILE = $env:NODE_EXTRA_CA_CERTS
}

function Invoke-Compose {
    & docker compose --project-name sure-dev --env-file $envPath -f $composePath @args
    if ($LASTEXITCODE -ne 0) { throw "Docker Compose failed (exit $LASTEXITCODE)." }
}

function Get-SourceWatcher {
    Get-CimInstance Win32_Process -Filter "Name = 'docker.exe' OR Name = 'docker-compose.exe'" |
        Where-Object { $_.CommandLine -and $_.CommandLine.Contains($composePath) -and $_.CommandLine.Contains('watch') }
}

function Start-SourceWatcher {
    if (Get-SourceWatcher) { return }
    $watchArgs = @('compose', '--project-name', 'sure-dev', '--env-file', $envPath,
        '-f', $composePath, 'watch', '--no-up', 'app') | ForEach-Object { '"{0}"' -f $_ }
    $process = Start-Process -FilePath 'docker' -ArgumentList $watchArgs -WindowStyle Hidden -PassThru `
        -RedirectStandardOutput (Join-Path $repoRoot 'log/local-compose-watch.log') `
        -RedirectStandardError (Join-Path $repoRoot 'log/local-compose-watch-error.log')
    Set-Content -LiteralPath $watchPidPath -Value $process.Id
}

Push-Location $repoRoot
try {
    switch ($Action) {
        'Setup' {
            Invoke-Compose build app
            Invoke-Compose up -d db redis
            Invoke-Compose run --rm -v "${repoRoot}:/checkout:ro" app bash -c 'rsync -a --delete --exclude=/.git --include=/.env*.example --exclude=/.env* --exclude=/node_modules --exclude=/storage --exclude=/tmp --exclude=/log --exclude=/app/assets/builds --exclude=/public/assets --exclude=/.codegraph /checkout/ /workspace/ && bundle install && npm ci && bundle exec ruby bin/rails db:prepare && bundle exec ruby bin/rails runner bin/setup-local-dev.rb && bundle exec ruby bin/rails tailwindcss:build'
            Invoke-Compose up -d app worker css
            Start-SourceWatcher
        }
        'Start' { Invoke-Compose up -d app worker css; Start-SourceWatcher }
        'Stop' {
            $watchers = @(Get-SourceWatcher)
            $watcherIds = @($watchers.ProcessId)
            foreach ($watcher in $watchers) {
                if ($watcher.ParentProcessId -notin $watcherIds) {
                    & taskkill /PID $watcher.ProcessId /T /F | Out-Null
                    if ($LASTEXITCODE -ne 0) { throw 'Unable to stop the source watcher.' }
                }
            }
            if (Test-Path -LiteralPath $watchPidPath) { Remove-Item -LiteralPath $watchPidPath }
            Invoke-Compose down
        }
        'Logs' { Invoke-Compose logs --tail 100 -f app worker css }
        'Test' {
            Invoke-Compose run --rm app env -i PATH=/usr/local/bin:/usr/bin:/bin BUNDLE_PATH=/bundle `
                RAILS_ENV=test PARALLEL_WORKERS=4 DB_HOST=db POSTGRES_USER=postgres `
                POSTGRES_PASSWORD=local-development-only REDIS_URL=redis://redis:6379/1 `
                bundle exec ruby bin/rails test
        }
        'Console' { Invoke-Compose exec app bundle exec ruby bin/rails console }
    }
} finally {
    Pop-Location
}

if ($Action -in @('Setup', 'Start')) {
    Write-Host 'Sure locale: http://localhost:3100'
    Write-Host 'Credenziali locali: .env.development.local (DEV_EMAIL e DEV_PASSWORD)'
}
