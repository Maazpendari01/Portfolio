# Portfolio API Health Checker
# Monitors website status, uptime, and response time

# Configuration
$WebsiteUrl = "http://localhost"
$ApiUrl = "http://localhost:8000"
$CheckInterval = 30  # seconds
$LogFile = "health-check-log.txt"

# Initialize
Write-Host "=== Portfolio Health Checker ===" -ForegroundColor Cyan
Write-Host "Monitoring: $WebsiteUrl" -ForegroundColor Yellow
Write-Host "API: $ApiUrl" -ForegroundColor Yellow
Write-Host "Press Ctrl+C to stop`n" -ForegroundColor Gray

# Function to check website
function Test-Website {
    param (
        [string]$Url
    )

    try {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 10
        $stopwatch.Stop()

        return @{
            Status = "Online"
            StatusCode = $response.StatusCode
            ResponseTime = $stopwatch.ElapsedMilliseconds
            Success = $true
        }
    }
    catch {
        return @{
            Status = "Offline"
            StatusCode = 0
            ResponseTime = 0
            Success = $false
            Error = $_.Exception.Message
        }
    }
}

# Function to check API health
function Test-ApiHealth {
    param (
        [string]$Url
    )

    try {
        $healthUrl = "$Url/health"
        $response = Invoke-RestMethod -Uri $healthUrl -Method Get -TimeoutSec 10

        return @{
            Status = $response.status
            ResponseTime = $response.response_time
            Success = $true
        }
    }
    catch {
        return @{
            Status = "Unhealthy"
            ResponseTime = 0
            Success = $false
            Error = $_.Exception.Message
        }
    }
}

# Function to get API metrics
function Get-ApiMetrics {
    param (
        [string]$Url
    )

    try {
        $metricsUrl = "$Url/metrics"
        $metrics = Invoke-RestMethod -Uri $metricsUrl -Method Get -TimeoutSec 10
        return $metrics
    }
    catch {
        return $null
    }
}

# Function to log results
function Write-Log {
    param (
        [string]$Message
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] $Message"
    Add-Content -Path $LogFile -Value $logMessage
}

# Function to display status
function Show-Status {
    param (
        [hashtable]$WebResult,
        [hashtable]$ApiResult,
        [object]$Metrics
    )

    Clear-Host
    Write-Host "=== Portfolio Health Monitor ===" -ForegroundColor Cyan
    Write-Host "Last Check: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n" -ForegroundColor Gray

    # Website Status
    Write-Host "WEBSITE STATUS" -ForegroundColor Yellow
    if ($WebResult.Success) {
        Write-Host "  Status: " -NoNewline
        Write-Host "✓ $($WebResult.Status)" -ForegroundColor Green
        Write-Host "  Response Time: $($WebResult.ResponseTime)ms"
        Write-Host "  Status Code: $($WebResult.StatusCode)"
    }
    else {
        Write-Host "  Status: " -NoNewline
        Write-Host "✗ $($WebResult.Status)" -ForegroundColor Red
        Write-Host "  Error: $($WebResult.Error)" -ForegroundColor Red
    }

    Write-Host "`nAPI HEALTH" -ForegroundColor Yellow
    if ($ApiResult.Success) {
        Write-Host "  Status: " -NoNewline
        Write-Host "✓ $($ApiResult.Status)" -ForegroundColor Green
        Write-Host "  Response Time: $($ApiResult.ResponseTime)ms"
    }
    else {
        Write-Host "  Status: " -NoNewline
        Write-Host "✗ $($ApiResult.Status)" -ForegroundColor Red
        Write-Host "  Error: $($ApiResult.Error)" -ForegroundColor Red
    }

    # System Metrics (if available)
    if ($Metrics) {
        Write-Host "`nSYSTEM METRICS" -ForegroundColor Yellow
        Write-Host "  CPU Usage: $($Metrics.cpu.usage_percent)%"
        Write-Host "  Memory: $($Metrics.memory.used_gb)GB / $($Metrics.memory.total_gb)GB ($($Metrics.memory.percent)%)"
        Write-Host "  Disk: $($Metrics.disk.used_gb)GB / $($Metrics.disk.total_gb)GB ($($Metrics.disk.percent)%)"
    }

    Write-Host "`nNext check in $CheckInterval seconds..." -ForegroundColor Gray
    Write-Host "Press Ctrl+C to stop" -ForegroundColor DarkGray
}

# Main monitoring loop
try {
    while ($true) {
        # Check website
        $webResult = Test-Website -Url $WebsiteUrl

        # Check API
        $apiResult = Test-ApiHealth -Url $ApiUrl

        # Get metrics
        $metrics = Get-ApiMetrics -Url $ApiUrl

        # Display status
        Show-Status -WebResult $webResult -ApiResult $apiResult -Metrics $metrics

        # Log results
        $logEntry = "Website: $($webResult.Status) ($($webResult.ResponseTime)ms) | API: $($apiResult.Status) ($($apiResult.ResponseTime)ms)"
        Write-Log -Message $logEntry

        # Alert on failure
        if (-not $webResult.Success) {
            Write-Host "`n⚠ ALERT: Website is offline!" -ForegroundColor Red -BackgroundColor Yellow
            [System.Console]::Beep(1000, 500)
        }

        if (-not $apiResult.Success) {
            Write-Host "`n⚠ ALERT: API is unhealthy!" -ForegroundColor Red -BackgroundColor Yellow
            [System.Console]::Beep(1000, 500)
        }

        # Wait before next check
        Start-Sleep -Seconds $CheckInterval
    }
}
catch {
    Write-Host "`nMonitoring stopped: $_" -ForegroundColor Red
}
finally {
    Write-Host "`nHealth checker stopped." -ForegroundColor Yellow
}
