# =============================================================================
# Automation API - Get Users
# =============================================================================
# This script retrieves all users from a BC environment using Automation API
# Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/api/dynamics_user_get
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

$environmentName = "Sandbox7"  # or "Sandbox", "Test", "Production" etc.
$companyId = "5eaf2104-7bd0-f011-8bce-7ced8d9d8de2"  # CRONUS USA, Inc. Use examples\04-automation-api-get-companies.ps1 to get the company ID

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


# Automation API endpoint for users
$baseUrl = "https://api.businesscentral.dynamics.com/v2.0/$tenantId/$environmentName/api/microsoft/automation/v2.0"
$usersUrl = "$baseUrl/companies($companyId)/users"

Write-Host "Fetching users from environment: $environmentName" -ForegroundColor Yellow

$users = Invoke-RestMethod -Uri $usersUrl -Headers $headers -Method Get

Write-Host "`nUsers found: $($users.value.Count)" -ForegroundColor Green
Write-Host "===================================================================================================="

# Display as table
$users.value | Select-Object @{N='User Name';E={$_.userName}}, 
                             @{N='Display Name';E={$_.displayName}}, 
                             @{N='Email';E={$_.email}},
                             @{N='State';E={$_.state}},
                             @{N='License Type';E={$_.licenseType}} |
              Format-Table -AutoSize
