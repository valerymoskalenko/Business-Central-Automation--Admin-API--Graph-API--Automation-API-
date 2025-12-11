# =============================================================================
# Admin Center API - Session Management
# =============================================================================
# This script demonstrates how to view and manage user sessions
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
# Function: Get Active Sessions
# -----------------------------------------------------------------------------
function Get-BCSessions {
    param(
        [string]$Token,
        [string]$EnvironmentName
    )
    
    $headers = @{
        "Authorization" = "Bearer $Token"
        "Content-Type"  = "application/json"
    }
    
    $apiVersion = "v2.28"
    $sessionsUrl = "https://api.businesscentral.dynamics.com/admin/$apiVersion/applications/businesscentral/environments/$EnvironmentName/sessions"
    
    $sessions = Invoke-RestMethod -Uri $sessionsUrl -Headers $headers -Method Get
    return $sessions.value
}

# -----------------------------------------------------------------------------
# Function: Terminate a Session
# -----------------------------------------------------------------------------
function Stop-BCSession {
    param(
        [string]$Token,
        [string]$EnvironmentName,
        [int]$SessionId
    )
    
    $headers = @{
        "Authorization" = "Bearer $Token"
        "Content-Type"  = "application/json"
    }
    
    $apiVersion = "v2.28"
    $deleteUrl = "https://api.businesscentral.dynamics.com/admin/$apiVersion/applications/businesscentral/environments/$EnvironmentName/sessions/$SessionId"
    
    Invoke-RestMethod -Uri $deleteUrl -Headers $headers -Method Delete
}

# -----------------------------------------------------------------------------
# Main Script
# -----------------------------------------------------------------------------

# Get access token
$token = Get-BCAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret

Write-Host "Fetching active sessions for environment: $environmentName" -ForegroundColor Yellow

$sessions = Get-BCSessions -Token $token -EnvironmentName $environmentName

if ($sessions.Count -eq 0) {
    Write-Host "`nNo active sessions found." -ForegroundColor Yellow
}
else {
    Write-Host "`nActive Sessions: $($sessions.Count)" -ForegroundColor Green
    Write-Host "===================================================================================================="
    
    $sessions | Select-Object sessionId, 
                              userId, 
                              @{N='Client Type';E={$_.clientType}},
                              @{N='Login Time';E={$_.logOnDateTime}},
                              @{N='Client Computer';E={$_.clientComputerName}} |
               Format-Table -AutoSize
    
    # Example: Terminate a specific session (uncomment to use)
    # $sessionToTerminate = 12345
    # Write-Host "`nTerminating session $sessionToTerminate..." -ForegroundColor Yellow
    # Stop-BCSession -Token $token -EnvironmentName $environmentName -SessionId $sessionToTerminate
    # Write-Host "Session terminated." -ForegroundColor Green
}
