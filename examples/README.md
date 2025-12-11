# Business Central API - PowerShell Examples

This folder contains PowerShell examples for working with Business Central APIs.

## Prerequisites

1. **Microsoft Entra ID App Registration** with:
   - Client ID
   - Client Secret (or Certificate)
   - API Permissions:
     - `https://api.businesscentral.dynamics.com/.default` (for BC APIs)
     - `https://graph.microsoft.com/Financials.ReadWrite.All` (for Graph API)

2. **PowerShell 5.1+** or **PowerShell Core 7+**

3. **Business Central Environment** with appropriate licenses

## Configuration

1. Copy `.env.example` to `.env`
2. Fill in your credentials:

```ini
TENANT_ID=00000000-0000-0000-0000-000000000000
CLIENT_ID=00000000-0000-0000-0000-000000000000
CLIENT_SECRET=your-client-secret-here
```

The `00-config.ps1` script automatically loads these values. Each script dot-sources this config file.

## Examples

| Script | Description |
|--------|-------------|
| `00-config.ps1` | Configuration loader (loads .env file) |
| `01-get-access-token.ps1` | OAuth 2.0 token acquisition with JWT parsing |
| `02-get-environments.ps1` | List all BC environments (Admin Center API) |
| `03-admin-api-get-apps.ps1` | List installed apps (Admin Center API) |
| `04-automation-api-get-companies.ps1` | List companies (Automation API) |
| `05-automation-api-get-users.ps1` | List users (Automation API) |
| `06-automation-api-get-extensions.ps1` | List extensions (Automation API) |
| `07-admin-api-manage-sessions.ps1` | View/terminate user sessions (Admin Center API) |
| `08-graph-api-get-customers.ps1` | Get customers via Graph API (Beta, S2S) |
| `09-admin-api-export-database.ps1` | Export database to .bacpac (Admin Center API) |
| `10-automation-api-import-users-from-m365.ps1` | Import users from Microsoft 365 |
| `11-get-environments-delegated.ps1` | List environments using delegated auth |
| `12-graph-api-get-items-delegated.ps1` | Get customers & items via Graph API (Delegated) |

## Security Best Practices

⚠️ **Never commit `.env` to source control!**

Add to `.gitignore`:

```gitignore
.env
```

- Use Azure Key Vault for production
- Use managed identities where possible

## Troubleshooting

### Common Errors

| Error | Solution |
|-------|----------|
| `401 Unauthorized` | Check credentials and permissions |
| `403 Forbidden` | Admin consent may be required |
| `404 Not Found` | Verify environment name and API version |
| `429 Too Many Requests` | Implement retry with exponential backoff |
| `NoEnvironment` (Graph API) | Graph API requires environment named exactly "Production" |

## Resources

- [Admin Center API Docs](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api)
- [Automation API Docs](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/itpro-introduction-to-automation-apis)
- [Graph API BC Reference](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-graph-reference?view=graph-rest-beta)
