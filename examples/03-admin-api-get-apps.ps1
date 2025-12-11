# =============================================================================
# Admin Center API - Get Installed Apps
# =============================================================================
# This script retrieves all installed apps in a BC environment
# Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_app_management#get-installed-apps
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

$environmentName = "Sandbox7"  # or "Sandbox", "Test", "Production" etc.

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
# Main Script
# -----------------------------------------------------------------------------

# Get access token
$token = Get-BCAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret

# Prepare headers
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type"  = "application/json"
}

# Admin Center API endpoint for installed apps
$apiVersion = "v2.28"
$appsUrl = "https://api.businesscentral.dynamics.com/admin/$apiVersion/applications/businesscentral/environments/$environmentName/apps"

Write-Host "Fetching installed apps for environment: $environmentName" -ForegroundColor Yellow

$apps = Invoke-RestMethod -Uri $appsUrl -Headers $headers -Method Get

Write-Host "`nInstalled Apps: $($apps.value.Count)" -ForegroundColor Green
Write-Host "================================================================================"

# Display as table
$apps.value | Select-Object @{N='App Name';E={$_.name}}, 
                            @{N='Publisher';E={$_.publisher}}, 
                            @{N='Version';E={$_.version}},
                            @{N='State';E={$_.state}} |
              Format-Table -AutoSize
