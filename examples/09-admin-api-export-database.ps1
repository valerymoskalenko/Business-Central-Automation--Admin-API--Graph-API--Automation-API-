# =============================================================================
# Admin Center API - Export Database
# =============================================================================
# This script initiates a database export for a BC environment
# The export creates a .bacpac file in Azure storage
# https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environment_database_export
# Note: If you see error: "The Microsoft Entra tenant does not have any Business Central service plans."
# make sure you have a paid BC license
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

$environmentName = "Production"  # or "Sandbox", "Test", "Production" etc.

# -----------------------------------------------------------------------------
# Function: Get Access Token
# -----------------------------------------------------------------------------
function Get-BCAccessToken {
    param(
        [string]$TenantId,
        [string]$ClientId,
        [string]$ClientSecret,
        [string]$Scope = "https://api.businesscentral.dynamics.com/.default"
    )
    
    $tokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
    
    $body = @{
        grant_type    = "client_credentials"
        client_id     = $ClientId
        client_secret = $ClientSecret
        scope         = $Scope
    }
    
    $response = Invoke-RestMethod -Uri $tokenUrl -Method Post -Body $body -ContentType "application/x-www-form-urlencoded"
        
    Write-Host "Access token acquired successfully!" -ForegroundColor Green
    Write-Host "Token expires in: $($response.expires_in) seconds"
    
    return $response.access_token
}

# -----------------------------------------------------------------------------
# Function: Start Database Export
# -----------------------------------------------------------------------------
function Start-BCDatabaseExport {
    param(
        [string]$Token,
        [string]$EnvironmentName,
        [string]$StorageAccountSasUri,
        [string]$ContainerName,
        [string]$BlobName
    )
    
    $headers = @{
        "Authorization" = "Bearer $Token"
        "Content-Type"  = "application/json"
    }
    
    $apiVersion = "v2.28"
    $applicationFamily = "BusinessCentral"
    $exportUrl = "https://api.businesscentral.dynamics.com/admin/$apiVersion/exports/applications/$applicationFamily/environments/$EnvironmentName"

    $body = @{
        storageAccountSasUri = $StorageAccountSasUri
        container            = $ContainerName
        blob                 = $BlobName
    } | ConvertTo-Json

    $response = Invoke-RestMethod -Uri $exportUrl -Headers $headers -Method Post -Body $body
    return $response
}

# -----------------------------------------------------------------------------
# Function: Get Database Export Metrics
# -----------------------------------------------------------------------------
function Get-BCDatabaseExportMetrics {
    param(
        [string]$Token,
        [string]$EnvironmentName
    )
    
    $headers = @{
        "Authorization" = "Bearer $Token"
    }
    
    $apiVersion = "v2.28"
    $applicationFamily = "BusinessCentral"

    # GET /admin/{apiVersion}/exports/applications/{applicationFamily}/environments/{environmentName}/metrics
    $metricsUrl = "https://api.businesscentral.dynamics.com/admin/$apiVersion/exports/applications/$applicationFamily/environments/$EnvironmentName/metrics"

    $response = Invoke-RestMethod -Uri $metricsUrl -Headers $headers -Method Get

    return $response
}

# -----------------------------------------------------------------------------
# Function: Get Database Export History
# -----------------------------------------------------------------------------
function Get-BCDatabaseExportHistory {
    param(
        [string]$Token,
        [string]$EnvironmentName,
        [datetime]$StartTime = (Get-Date).AddDays(-30),
        [datetime]$EndTime = (Get-Date)
    )
    
    $headers = @{
        "Authorization" = "Bearer $Token"
    }
    
    $apiVersion = "v2.28"

    # GET /admin/{apiVersion}/exports/history?start={startTime}&end={endTime}
    $startParam = [uri]::EscapeDataString($StartTime.ToUniversalTime().ToString("o"))
    $endParam   = [uri]::EscapeDataString($EndTime.ToUniversalTime().ToString("o"))

    $historyUrl = "https://api.businesscentral.dynamics.com/admin/$apiVersion/exports/history?start=$startParam&end=$endParam"

    $response = Invoke-RestMethod -Uri $historyUrl -Headers $headers -Method Get

    # Filter to the requested environment and return the list (may be empty)
    if ($null -eq $response) {
        return @()
    }

    return $response | Where-Object { $_.environmentName -eq $EnvironmentName }
}

# -----------------------------------------------------------------------------
# Main Script
# -----------------------------------------------------------------------------

# Get access token
$token = Get-BCAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret

Write-Host "================================================================================"
Write-Host "Business Central Database Export" -ForegroundColor Cyan
Write-Host "Environment: $environmentName"
Write-Host "================================================================================"

# Check export metrics
Write-Host "`nChecking export metrics..." -ForegroundColor Yellow

$metrics = Get-BCDatabaseExportMetrics -Token $token -EnvironmentName $environmentName

Write-Host "`nExport Metrics:" -ForegroundColor Green
Write-Host "  Exports allowed per month: $($metrics.exportsPerMonth)"
Write-Host "  Exports remaining this month: $($metrics.exportsRemainingThisMonth)"

# Check export history
Write-Host "================================================================================"
Write-Host "`nChecking export history (last 30 days)..." -ForegroundColor Yellow

$history = Get-BCDatabaseExportHistory -Token $token -EnvironmentName $environmentName

if ($history.Count -gt 0) {
    Write-Host "`nExport History:" -ForegroundColor Green
    $history | Select-Object @{N='Time';E={$_.time}},
                             @{N='Container';E={$_.container}},
                             @{N='Blob';E={$_.blob}},
                             @{N='User';E={$_.user}} |
              Format-Table -AutoSize
} else {
    Write-Host "  No exports found in the last 30 days." -ForegroundColor Gray
}

# Uncomment below to initiate a new export
# NOTE: Replace the placeholders with your actual storage account SAS URI,
#       target container name, and desired .bacpac file name.
#
$storageAccountSasUri = "https://dyn235ea0f1568b777a.blob.core.windows.net/?sv=2024-11-04&ss=bfqt&srt=sco&sp=rwdlacupiytfx&se=2025-12-19T06:10:28Z&st=2025-12-11T21:55:28Z&spr=https&sig=6iho6XUokhBD8dYAdHbo8lnOqsz%2BS0R9OaL6iZY4Bbw%3D"
$containerName = "bcdatabaseexports"
$blobName = "bc-$($environmentName)-$(Get-Date -Format yyyyMMddHHmmss).bacpac"

Write-Host "`nStarting new database export..." -ForegroundColor Yellow
$result = Start-BCDatabaseExport -Token $token -EnvironmentName $environmentName -StorageAccountSasUri $storageAccountSasUri -ContainerName $containerName -BlobName $blobName
Write-Host "Export initiated successfully!" -ForegroundColor Green
Write-Host "Check back later for the download link."
