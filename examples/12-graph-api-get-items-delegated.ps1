# =============================================================================
# Microsoft Graph API - Get Items (Beta) - Delegated User Flow
# =============================================================================
# This script retrieves items from BC via Microsoft Graph API
# Uses delegated (user) authentication flow
# Note: Graph API for BC is in Beta - not recommended for production
# Note: Works on Production environment only. Name of the Production environment MUST be Production. It will fail if you have a different name, like "Prod" or "Production-US".
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

$redirectUri = "http://localhost"  # Must be registered in Azure app
$userEmail = ""  # Optional: Set your email to enable silent authentication (e.g., "user@company.com")

# -----------------------------------------------------------------------------
# Function: Get Delegated Access Token for Graph API (Interactive Login)
# -----------------------------------------------------------------------------
function Get-GraphDelegatedAccessToken {
    param(
        [string]$TenantId,
        [string]$ClientId,
        [string]$ClientSecret,
        [string]$RedirectUri,
        [string]$LoginHint = ""  # Optional: pre-fill username to skip account picker
    )
    
    # For delegated flow, use specific Graph permissions (not .default)
    # Financials.ReadWrite.All is required for BC data access via Graph
    $scope = "https://graph.microsoft.com/Financials.ReadWrite.All offline_access"
    $authUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/authorize"
    $tokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
    
    # Build authorization URL
    $authParams = @(
        "client_id=$ClientId"
        "response_type=code"
        "redirect_uri=$([System.Uri]::EscapeDataString($RedirectUri))"
        "scope=$([System.Uri]::EscapeDataString($scope))"
        "response_mode=query"
        "prompt=select_account"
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
    
    # Exchange code for token
    $body = @{
        grant_type    = "authorization_code"
        client_id     = $ClientId
        client_secret = $ClientSecret
        code          = $authCode
        redirect_uri  = $RedirectUri
        scope         = $scope
    }
    
    $response = Invoke-RestMethod -Uri $tokenUrl -Method Post -Body $body -ContentType "application/x-www-form-urlencoded"
    
    Write-Host "Access token acquired successfully!" -ForegroundColor Green
    Write-Host "Token expires in: $($response.expires_in) seconds"
    
    return $response.access_token
}

# -----------------------------------------------------------------------------
# Main Script
# -----------------------------------------------------------------------------

# Get delegated access token
Write-Host "Acquiring Graph API delegated access token..." -ForegroundColor Yellow
$token = Get-GraphDelegatedAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret -RedirectUri $redirectUri -LoginHint $userEmail

# Prepare headers
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type"  = "application/json"
}

# Step 1: Get companies https://learn.microsoft.com/en-us/graph/api/dynamics-companies-get?view=graph-rest-beta
Write-Host "Fetching companies from Graph API..." -ForegroundColor Yellow
$companiesUrl = "https://graph.microsoft.com/beta/financials/companies"
# If you get error "Environment does not exist.", ensure that the BC Production environment is created and has at least one company. 
# Graph API works only with Production environments.

$companies = Invoke-RestMethod -Uri $companiesUrl -Headers $headers -Method Get

if ($companies.value.Count -eq 0) {
    Write-Host "No companies found." -ForegroundColor Yellow
    exit
}

Write-Host "Companies found: $($companies.value.Count)" -ForegroundColor Green
$companies.value | FT

# Use first company
$companyId = $companies.value[0].id
$companyName = $companies.value[0].name
Write-Host "Using company: $companyName ($companyId)" -ForegroundColor Cyan

#$companyId = '5eaf2104-7bd0-f011-8bce-7ced8d9d8de2' # Cronus USA, for testing

# Step 2: Get customers for the company
# https://learn.microsoft.com/en-us/graph/api/dynamics-customer-get?view=graph-rest-beta
Write-Host "`nFetching customers..." -ForegroundColor Yellow
$customersUrl = "https://graph.microsoft.com/beta/financials/companies/$companyId/customers"

$customers = Invoke-RestMethod -Uri $customersUrl -Headers $headers -Method Get

Write-Host "`nCustomers found: $($customers.value.Count)" -ForegroundColor Green
Write-Host "===================================================================================================="

$customers.value | Select-Object @{N='No.';E={$_.number}},
                                 displayName,
                                 @{N='Type';E={$_.type}},
                                 @{N='Email';E={$_.email}},
                                 @{N='Phone';E={$_.phoneNumber}},
                                 @{N='Balance';E={$_.balance}} |
                  Format-Table -AutoSize

# Step 3: Get items for the company
# https://learn.microsoft.com/en-us/graph/api/dynamics-item-get?view=graph-rest-beta
Write-Host "`nFetching items..." -ForegroundColor Yellow
$itemsUrl = "https://graph.microsoft.com/beta/financials/companies/$companyId/items"

$items = Invoke-RestMethod -Uri $itemsUrl -Headers $headers -Method Get

Write-Host "`nItems found: $($items.value.Count)" -ForegroundColor Green
Write-Host "===================================================================================================="

$items.value | Select-Object @{N='No.';E={$_.number}},
                             displayName,
                             @{N='Type';E={$_.type}},
                             @{N='Unit Price';E={$_.unitPrice}},
                             @{N='Unit Cost';E={$_.unitCost}},
                             @{N='Inventory';E={$_.inventory}} |
              Format-Table -AutoSize
