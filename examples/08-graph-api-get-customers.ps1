# =============================================================================
# Microsoft Graph API - Get Customers (Beta)
# =============================================================================
# This script retrieves customers from BC via Microsoft Graph API
# Note: Graph API for BC is in Beta - not recommended for production
# Use examples\12-graph-api-get-items-delegated.ps1 (at least delegated flow works as intended)
# =============================================================================
$ErrorActionPreference = 'Stop' # Stop script on any error (cmdlets and native commands)

# Load configuration from .env file (supports both script and interactive execution)
$configPath = if ($PSScriptRoot) { "$PSScriptRoot\00-config.ps1" } else { ".\examples\00-config.ps1" }
. $configPath

# -----------------------------------------------------------------------------
# Function: Get Access Token for Graph API
# -----------------------------------------------------------------------------
function Get-GraphAccessToken {
    param(
        [string]$TenantId,
        [string]$ClientId,
        [string]$ClientSecret
    )
    
    $tokenUrl = "https://login.microsoftonline.com/$TenantId/oauth2/v2.0/token"
    
    # Note: Different scope for Graph API
    $body = @{
        grant_type    = "client_credentials"
        client_id     = $ClientId
        client_secret = $ClientSecret
        scope         = "https://graph.microsoft.com/.default"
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
Write-Host "Acquiring Graph API access token..." -ForegroundColor Yellow
$token = Get-GraphAccessToken -TenantId $tenantId -ClientId $clientId -ClientSecret $clientSecret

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
                                 @{N='Email';E={$_.email}},
                                 @{N='Phone';E={$_.phoneNumber}},
                                 @{N='City';E={$_.city}},
                                 @{N='Country';E={$_.country}} |
                  Format-Table -AutoSize
