# =============================================================================
# Get Access Token for Business Central APIs
# =============================================================================
# This script demonstrates how to obtain an OAuth 2.0 access token
# using client credentials flow (application permissions)
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

# Resource/Scope for Business Central API
$scope = "https://api.businesscentral.dynamics.com/.default"

# Token endpoint
$tokenUrl = "https://login.microsoftonline.com/$tenantId/oauth2/v2.0/token"

# Request body
$body = @{
    grant_type    = "client_credentials"
    client_id     = $clientId
    client_secret = $clientSecret
    scope         = $scope
}

# Get the token
$response = Invoke-RestMethod -Uri $tokenUrl -Method Post -Body $body -ContentType "application/x-www-form-urlencoded"

$accessToken = $response.access_token

Write-Host "Access token acquired successfully!" -ForegroundColor Green
Write-Host "Token expires in: $($response.expires_in) seconds ($($response.expires_in / 60) minutes) "
Write-Host "Token" $accessToken -ForegroundColor DarkGray

# Parse the token (JWT)
$tokenParts = $accessToken -split '\.'
if ($tokenParts.Length -ne 3) {
    Write-Host "Invalid token format" -ForegroundColor Red
    exit 1
}

# Decode the payload (Base64Url)
$payloadJson = [System.Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($tokenParts[1] + ('=' * ((4 - $tokenParts[1].Length % 4) % 4))))
$payload = $payloadJson | ConvertFrom-Json

# Display parsed values
Write-Host "Parsed Token Values:" -ForegroundColor Cyan
Write-Host "  Tenant ID: $($payload.tid)" -ForegroundColor Yellow
Write-Host "  App ID: $($payload.appid)" -ForegroundColor Yellow
Write-Host "  Audience: $($payload.aud)" -ForegroundColor Yellow
Write-Host "  Issued At: $([datetime]::FromFileTimeUtc($payload.iat * 10000000))" -ForegroundColor Yellow
Write-Host "  Expires At: $([datetime]::FromFileTimeUtc($payload.exp * 10000000))" -ForegroundColor Yellow

# Display roles
if ($payload.roles) {
    Write-Host "Roles:" -ForegroundColor Cyan
    $payload.roles | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
} else {
    Write-Host "No roles found in the token." -ForegroundColor Gray
}

# Return the token (can be used in subsequent scripts)
#return $accessToken
