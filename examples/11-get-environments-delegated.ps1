# =============================================================================
# Get Business Central Environments
# =============================================================================
# This script retrieves all BC environments for the tenant
# 
# Option A: Admin Center API (S2S / Client Credentials) - requires AdminCenter.ReadWrite.All
# Option B: Environments v1.1 API (Delegated / User Context) - for Connect Apps
#
# Documentation: 
#   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environments
#   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/api-get-environments
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

$redirectUri = "http://localhost"  # Must be registered in Azure app
$userEmail = ""  # Optional: Set your email to enable silent authentication (e.g., "user@company.com")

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
        [string]$RedirectUri,
        [string]$LoginHint = ""  # Optional: pre-fill username to skip account picker
    )
    
    $scope = "https://api.businesscentral.dynamics.com/.default" # OR "https://api.businesscentral.dynamics.com/.default offline_access"
    $authUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/authorize"
    $tokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
    
    # Build authorization URL with minimal prompts
    # prompt=select_account - Always show account picker
    # prompt=login - Force re-authentication
    # prompt=consent - Force consent dialog
    # prompt=none - Silent auth (fails if interaction required)
    # login_hint - Pre-fill username to skip account picker
    $authParams = @(
        "client_id=$ClientId"
        "response_type=code"
        "redirect_uri=$([System.Uri]::EscapeDataString($RedirectUri))"
        "scope=$([System.Uri]::EscapeDataString($scope))"
        "response_mode=query"
        "prompt=select_account"  # Use existing session, skip consent if already granted
        #"prompt=none" # Silent auth. $userEmail must be filled in. Must use login_hint to avoid account picker
    )
    
    # Add login_hint if provided to skip account picker
    if ($LoginHint) {
        $authParams += "login_hint=$([System.Uri]::EscapeDataString($LoginHint))"
    }
    
    $authRequestUrl = "$authUrl`?$($authParams -join '&')"
    
    # Open browser for user login
    Write-Host "Browser will open the following URL for authentication:" -ForegroundColor Gray
    Write-Host $authRequestUrl -ForegroundColor Cyan
    Write-Host "Opening browser for authentication..." -ForegroundColor Yellow
    Write-Host "After login, you will be redirected to: $RedirectUri" -ForegroundColor Gray
    Write-Host "Copy the FULL URL from the browser address bar and paste it below." -ForegroundColor Gray
    #Start-Process $authRequestUrl
    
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

# ===== OPTION A: Admin Center API (S2S) =====
Write-Host "===== Option A: Admin Center API (S2S) =====" -ForegroundColor Cyan
Write-Host "Acquiring S2S access token..." -ForegroundColor Yellow
$tokenS2S = Get-BCAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret
Write-Host "S2S token acquired!" -ForegroundColor Green

$headersS2S = @{
    "Authorization" = "Bearer $tokenS2S"
    "Content-Type"  = "application/json"
}

$environmentsUrlA = "https://api.businesscentral.dynamics.com/admin/v2.28/applications/businesscentral/environments"
Write-Host "Fetching environments from Admin Center API..." -ForegroundColor Yellow
$environmentsA = Invoke-RestMethod -Uri $environmentsUrlA -Headers $headersS2S -Method Get

Write-Host "`nEnvironments found (Admin Center API): $($environmentsA.value.Count)" -ForegroundColor Green
Write-Host "============================================================"

foreach ($env in $environmentsA.value) {
    Write-Host "`nEnvironment:  $($env.name)" -ForegroundColor Cyan
    Write-Host "  Type:         $($env.type)"
    Write-Host "  Country:      $($env.countryCode)"
    Write-Host "  Web Client:   $($env.webClientLoginUrl)"
}

# ===== OPTION B: Environments v1.1 API (Delegated) =====
Write-Host "`n===== Option B: Environments v1.1 API (Delegated) =====" -ForegroundColor Cyan
Write-Host "This endpoint requires delegated (user) permissions." -ForegroundColor Yellow

$tokenDelegated = Get-BCDelegatedAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret -RedirectUri $redirectUri -LoginHint $userEmail
Write-Host "Delegated token acquired!" -ForegroundColor Green

$headersDelegated = @{
    "Authorization" = "Bearer $tokenDelegated"
    "Content-Type"  = "application/json"
}

$environmentsUrlB = "https://api.businesscentral.dynamics.com/environments/v1.1"
Write-Host "Fetching environments from v1.1 API..." -ForegroundColor Yellow
$environmentsB = Invoke-RestMethod -Uri $environmentsUrlB -Headers $headersDelegated -Method Get

Write-Host "`nEnvironments found (v1.1 API): $($environmentsB.value.Count)" -ForegroundColor Green
Write-Host "============================================================"

foreach ($env in $environmentsB.value) {
    Write-Host "`nEnvironment:  $($env.name)" -ForegroundColor Cyan
    Write-Host "  Type:         $($env.type)"
    Write-Host "  Country:      $($env.countryCode)"
    Write-Host "  Web Client:   $($env.webClientLoginUrl)"
}
