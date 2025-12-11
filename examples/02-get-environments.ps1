# =============================================================================
# Admin Center API - Get Business Central Environments
# =============================================================================
# This script retrieves all BC environments for the tenant using Admin Center API
# Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environments
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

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
Write-Host "Acquiring access token..." -ForegroundColor Yellow
$token = Get-BCAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret

# Prepare headers
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type"  = "application/json"
}

# Admin Center API endpoint for environments
$apiVersion = "v2.28"
$environmentsUrl = "https://api.businesscentral.dynamics.com/admin/$apiVersion/applications/businesscentral/environments"

Write-Host "Fetching environments..." -ForegroundColor Yellow

$environments = Invoke-RestMethod -Uri $environmentsUrl -Headers $headers -Method Get

Write-Host "`nEnvironments found: $($environments.value.Count)" -ForegroundColor Green
Write-Host "================================================================================"

foreach ($env in $environments.value) {
    Write-Host "`nEnvironment:  $($env.name)" -ForegroundColor Cyan
    Write-Host "  Type:         $($env.type)"
    Write-Host "  Status:       $($env.status)"
    Write-Host "  Version:      $($env.applicationVersion)"
    Write-Host "  Country:      $($env.countryCode)"
}
