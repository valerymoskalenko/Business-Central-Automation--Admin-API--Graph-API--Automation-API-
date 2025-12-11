# =============================================================================
# Configuration Loader
# =============================================================================
# This script loads environment variables from .env file
# Dot-source this file at the beginning of other scripts:
#   . "$PSScriptRoot\00-config.ps1"
# =============================================================================

function Import-EnvFile {
    param(
        [string]$Path = "$PSScriptRoot\.env"
    )
    
    if (-not (Test-Path $Path)) {
        Write-Host "ERROR: Configuration file not found: $Path" -ForegroundColor Red
        Write-Host "Please copy .env.example to .env and fill in your values." -ForegroundColor Yellow
        exit 1
    }
    
    $envVars = @{}
    
    Get-Content $Path | ForEach-Object {
        # Skip empty lines and comments
        if ($_ -match '^\s*$' -or $_ -match '^\s*#') {
            return
        }
        
        # Parse KEY=VALUE
        if ($_ -match '^([^=]+)=(.*)$') {
            $key = $matches[1].Trim()
            $value = $matches[2].Trim()
            
            # Remove surrounding quotes if present
            if ($value -match '^[''"](.*)[''""]$') {
                $value = $matches[1]
            }
            
            $envVars[$key] = $value
        }
    }
    
    return $envVars
}

# Load configuration
$config = Import-EnvFile

# Export as script-level variables for easy access
$tenantId       = $config['TENANT_ID']
$clientId       = $config['CLIENT_ID']
$clientSecret   = $config['CLIENT_SECRET']

# Validate required values
if (-not $tenantId -or -not $clientId -or -not $clientSecret) {
    Write-Host "ERROR: Missing required configuration values (TENANT_ID, CLIENT_ID, CLIENT_SECRET)" -ForegroundColor Red
    exit 1
}

Write-Host " ===> Configuration loaded from .env" -ForegroundColor Gray
