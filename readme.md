# Business Central Automation API

Presentation and examples for Business Central APIs: Admin Center API, Automation API, and Graph API.

## 📁 Repository Structure

```text
├── examples/          # PowerShell scripts demonstrating API usage
├── slides/            # Presentation slides (Markdown)
└── readme.md          # This file
```

## 📖 Slides

| # | Slide | Description |
|---|-------|-------------|
| 1 | [Title](slides/01-title.md) | Introduction |
| 2 | [Authentication](slides/02-authentication.md) | OAuth 2.0, S2S, Delegated flows |
| 3 | [Get Environments](slides/03-get-environments.md) | Environment discovery APIs |
| 4 | [Admin Center API](slides/04-admin-center-api.md) | Environment management, apps, sessions |
| 5 | [Automation API](slides/05-automation-api.md) | Users, companies, extensions |
| 6 | [Graph API](slides/06-graph-api.md) | BC entities via Microsoft Graph (Beta) |
| 7 | [API Comparison](slides/07-api-comparison.md) | When to use which API |
| 8 | [Rate Limits](slides/08-rate-limits.md) | Throttling and best practices |
| 9 | [Resources](slides/09-resources.md) | Links and references |

## 💻 Examples

| # | Script | Description |
|---|--------|-------------|
| 00 | [00-config.ps1](examples/00-config.ps1) | Configuration loader (loads .env) |
| 01 | [01-get-access-token.ps1](examples/01-get-access-token.ps1) | OAuth 2.0 token with JWT parsing |
| 02 | [02-get-environments.ps1](examples/02-get-environments.ps1) | List BC environments |
| 03 | [03-admin-api-get-apps.ps1](examples/03-admin-api-get-apps.ps1) | List installed apps |
| 04 | [04-automation-api-get-companies.ps1](examples/04-automation-api-get-companies.ps1) | List companies |
| 05 | [05-automation-api-get-users.ps1](examples/05-automation-api-get-users.ps1) | List users |
| 06 | [06-automation-api-get-extensions.ps1](examples/06-automation-api-get-extensions.ps1) | List extensions |
| 07 | [07-admin-api-manage-sessions.ps1](examples/07-admin-api-manage-sessions.ps1) | View/terminate sessions |
| 08 | [08-graph-api-get-customers.ps1](examples/08-graph-api-get-customers.ps1) | Graph API customers (S2S) |
| 09 | [09-admin-api-export-database.ps1](examples/09-admin-api-export-database.ps1) | Export database to .bacpac |
| 10 | [10-automation-api-import-users-from-m365.ps1](examples/10-automation-api-import-users-from-m365.ps1) | Import users from M365 |
| 11 | [11-get-environments-delegated.ps1](examples/11-get-environments-delegated.ps1) | Environments (delegated auth) |
| 12 | [12-graph-api-get-items-delegated.ps1](examples/12-graph-api-get-items-delegated.ps1) | Graph API items (delegated) |

### 🚀 Quick Start

1. Copy `examples/.env.example` to `examples/.env`
2. Fill in your Azure AD credentials
3. Run any example script from the `examples/` folder

### ⚠️ Security

Never commit `.env` files to source control. Use Azure Key Vault or managed identities in production.

## 📚 Documentation Links

### Admin Center API

- [Admin Center API Overview](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api)
- [BCTech Samples](https://github.com/microsoft/BCTech/tree/master/samples/AdminCenterApi)

### Automation API

- [Automation API Overview](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/itpro-introduction-to-automation-apis)

### Graph API

- [Graph API BC Reference (Beta)](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-graph-reference?view=graph-rest-beta)

### Environment Discovery

- [Get Environments API](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/api-get-environments)
