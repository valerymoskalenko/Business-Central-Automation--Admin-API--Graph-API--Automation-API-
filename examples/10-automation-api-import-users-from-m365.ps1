# =============================================================================
# Automation API - Import Users from Microsoft 365
# =============================================================================
# This script imports new users from Microsoft 365 into Business Central
# using the getNewUsersFromOffice365 bound action
# 
# Uses S2S (client credentials) to fetch users, then delegated flow 
# (interactive login) to call the import action which requires user context
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

$environmentName = "Sandbox7"  # or "Sandbox", "Test", "Production" etc.
$companyId = "5eaf2104-7bd0-f011-8bce-7ced8d9d8de2"  # CRONUS USA, Inc. Use examples\04-automation-api-get-companies.ps1 to get the company ID

# Delegated flow configuration
$redirectUri = "http://localhost"  # Must be registered in Azure app as redirect URI

# -----------------------------------------------------------------------------
# Function: Get Access Token (S2S - Client Credentials)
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
    return $response.access_token
}

# -----------------------------------------------------------------------------
# Function: Get Delegated Access Token (Interactive Login)
# -----------------------------------------------------------------------------
function Get-BCDelegatedAccessToken {
    param(
        [string]$TenantId,
        [string]$ClientId,
        [string]$ClientSecret,
        [string]$RedirectUri
    )
    
    $scope = "https://api.businesscentral.dynamics.com/.default" # OR "https://api.businesscentral.dynamics.com/.default offline_access"
    $authUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/authorize"
    $tokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
    
    # Build authorization URL
    $authParams = @(
        "client_id=$ClientId"
        "response_type=code"
        "redirect_uri=$([System.Uri]::EscapeDataString($RedirectUri))"
        "scope=$([System.Uri]::EscapeDataString($scope))"
        "response_mode=query"
    )
    $authRequestUrl = "$authUrl`?$($authParams -join '&')"
    
    # Open browser for user login
    Write-Host "Browser will open the following URL for authentication:" -ForegroundColor Gray
    Write-Host $authRequestUrl -ForegroundColor Cyan
    Write-Host "Opening browser for authentication..." -ForegroundColor Yellow
    Write-Host "After login, you will be redirected to: $RedirectUri" -ForegroundColor Gray
    Write-Host "Copy the FULL URL from the browser address bar and paste it below." -ForegroundColor Gray
    # Start-Process $authRequestUrl
    
    # Get the authorization code from user
    Write-Host ""
    $redirectResponse = Read-Host "Paste the full redirect URL here"
    
    # Extract authorization code from URL
    $uri = [System.Uri]$redirectResponse
    $queryParams = [System.Web.HttpUtility]::ParseQueryString($uri.Query)
    $authCode = $queryParams["code"]
    
    if (-not $authCode) {
        throw "Could not extract authorization code from URL"
    }
    
    # Exchange code for token (include client_secret for confidential client)
    $body = @{
        grant_type    = "authorization_code"
        client_id     = $ClientId
        client_secret = $ClientSecret
        code          = $authCode
        redirect_uri  = $RedirectUri
        scope         = $scope
    }
    
    $response = Invoke-RestMethod -Uri $tokenUrl -Method Post -Body $body -ContentType "application/x-www-form-urlencoded"
    return $response.access_token
}

# -----------------------------------------------------------------------------
# Main Script
# -----------------------------------------------------------------------------

# Get access token
Write-Host "Acquiring access token..." -ForegroundColor Yellow
$token = Get-BCAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret
Write-Host "Access token acquired successfully!" -ForegroundColor Green

# Prepare headers
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type"  = "application/json"
}

# Base URL for Automation API
$baseUrl = "https://api.businesscentral.dynamics.com/v2.0/$tenantId/$environmentName/api/microsoft/automation/v2.0"

# Step 1: Get an existing user to call the bound action
Write-Host "`nFetching users..." -ForegroundColor Yellow
$usersUrl = "$baseUrl/companies($companyId)/users"
$users = Invoke-RestMethod -Uri $usersUrl -Headers $headers -Method Get

if ($users.value.Count -eq 0) {
    Write-Host "No users found in the company." -ForegroundColor Red
    exit
}

# Use the first user to invoke the bound action
$user = $users.value[0]
$userId = $user.userSecurityId
Write-Host "Using user: $($user.userName) to invoke the action" -ForegroundColor Cyan

# Step 2: Get delegated token for the import action (requires user context)
Write-Host "`n" + "================================================================================"
Write-Host "The import action requires delegated permissions (user context)." -ForegroundColor Yellow
Write-Host "You will be prompted to sign in with a user that has SUPER permissions in BC."
Write-Host "================================================================================"

$delegatedToken = Get-BCDelegatedAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret -RedirectUri $redirectUri
Write-Host "Delegated access token acquired successfully!" -ForegroundColor Green

# Prepare headers with delegated token
$delegatedHeaders = @{
    "Authorization" = "Bearer $delegatedToken"
    "Content-Type"  = "application/json"
}

# Step 3: Call getNewUsersFromOffice365 bound action (with delegated token)
Write-Host "`nImporting new users from Microsoft 365..." -ForegroundColor Yellow
$importUrl = "$baseUrl/companies($companyId)/users($userId)/Microsoft.NAV.getNewUsersFromOffice365"

$response = Invoke-WebRequest -Uri $importUrl -Headers $delegatedHeaders -Method Post

if ($response.StatusCode -eq 204) {
    Write-Host "Users imported successfully from Microsoft 365!" -ForegroundColor Green
    Write-Host "Response code: 204 (No Content)" -ForegroundColor Gray
}
else {
    Write-Host "Unexpected response code: $($response.StatusCode)" -ForegroundColor Yellow
}

# Step 4: Show updated user list
Write-Host "`nFetching updated user list..." -ForegroundColor Yellow
$updatedUsers = Invoke-RestMethod -Uri $usersUrl -Headers $headers -Method Get

Write-Host "`nUsers in Business Central: $($updatedUsers.value.Count)" -ForegroundColor Green
Write-Host "================================================================================"

$updatedUsers.value | Select-Object @{N='User Name';E={$_.userName}}, 
                                    @{N='Display Name';E={$_.displayName}}, 
                                    @{N='Email';E={$_.email}},
                                    @{N='State';E={$_.state}} |
                     Format-Table -AutoSize
