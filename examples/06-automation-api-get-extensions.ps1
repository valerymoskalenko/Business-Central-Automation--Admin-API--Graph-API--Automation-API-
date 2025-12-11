# =============================================================================
# Automation API - Get Extensions
# =============================================================================
# This script retrieves all extensions from a BC environment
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

# Automation API endpoint for extensions
$baseUrl = "https://api.businesscentral.dynamics.com/v2.0/$tenantId/$environmentName/api/microsoft/automation/v2.0"
$extensionsUrl = "$baseUrl/companies($companyId)/extensions"

Write-Host "Fetching extensions from environment: $environmentName" -ForegroundColor Yellow

$extensions = Invoke-RestMethod -Uri $extensionsUrl -Headers $headers -Method Get

Write-Host "`nExtensions found: $($extensions.value.Count)" -ForegroundColor Green
Write-Host "===================================================================================================="

# Group by publisher
$grouped = $extensions.value | Group-Object publisher | Sort-Object Name

foreach ($group in $grouped) {
    Write-Host "`nPublisher: $($group.Name)" -ForegroundColor Cyan
    Write-Host "--------------------------------------------------"
    
    $group.Group | ForEach-Object {
        Write-Host "  $($_.displayName) v$($_.versionMajor).$($_.versionMinor).$($_.versionBuild).$($_.versionRevision)"
    }
}

# Summary table
Write-Host "`n===================================================================================================="
Write-Host "Summary Table:" -ForegroundColor Yellow
$extensions.value | Select-Object @{N='Name';E={$_.displayName}}, 
                                  publisher,
                                  @{N='Version';E={"$($_.versionMajor).$($_.versionMinor).$($_.versionBuild)"}},
                                  isInstalled |
                   Sort-Object publisher, Name |
                   Format-Table -AutoSize
