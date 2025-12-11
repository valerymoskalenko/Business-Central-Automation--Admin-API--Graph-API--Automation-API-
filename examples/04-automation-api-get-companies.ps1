# =============================================================================
# Automation API - Get Companies
# =============================================================================
# This script retrieves all companies from a BC environment
# Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/api/dynamics_company_get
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

# Automation API endpoint for companies
$baseUrl = "https://api.businesscentral.dynamics.com/v2.0/$tenantId/$environmentName/api/microsoft/automation/v2.0"
$companiesUrl = "$baseUrl/companies"

Write-Host "Fetching companies from environment: $environmentName" -ForegroundColor Yellow

$companies = Invoke-RestMethod -Uri $companiesUrl -Headers $headers -Method Get

Write-Host "`nCompanies found: $($companies.value.Count)" -ForegroundColor Green
Write-Host "================================================================================"

foreach ($company in $companies.value) {
    Write-Host "`nCompany: $($company.name)" -ForegroundColor Cyan
    Write-Host "  ID:           $($company.id)"
    Write-Host "  Display Name: $($company.displayName)"
    Write-Host "  Business Profile ID: $($company.businessProfileId)"
}

# Also output as table
Write-Host "`n================================================================================"
$companies.value | Select-Object id, name, displayName | Format-Table -AutoSize

Write-Host "`n================================================================================"
Write-Host "Listing automation companies per company..." -ForegroundColor Yellow

foreach ($company in $companies.value) {
    $automationCompaniesUrl = "$baseUrl/companies($($company.id))/automationCompanies"

    Write-Host "`nCompany: $($company.name)" -ForegroundColor Cyan
    Write-Host "  Automation companies URL: $automationCompaniesUrl"

    $automationCompanies = Invoke-RestMethod -Uri $automationCompaniesUrl -Headers $headers -Method Get

    if (-not $automationCompanies.value -or $automationCompanies.value.Count -eq 0) {
        Write-Host "  No automation companies found." -ForegroundColor DarkYellow
        continue
    }

    Write-Host "  Automation companies found: $($automationCompanies.value.Count)" -ForegroundColor Green
    foreach ($ac in $automationCompanies.value) {
        Write-Host "    Automation Company: $($ac.name)"
        Write-Host "      ID:           $($ac.id)"
        Write-Host "      Display Name: $($ac.displayName)"
        Write-Host "      Business Profile ID: $($ac.businessProfileId)"
        Write-Host "      Evaluation:   $($ac.evaluationCompany)"
    }
}
Write-Host "`n================================================================================"
