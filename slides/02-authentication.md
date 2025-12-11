# Authentication & Authorization

---

## Microsoft Entra ID (Azure AD)

All BC APIs require authentication via Microsoft Entra ID

---

## Authentication Methods

| Method | Use Case |
|--------|----------|
| **Delegated (user)** | Interactive apps, user context |
| **Application (service)** | Background services, automation |

---

## Required Setup

1. Register an application in Microsoft Entra ID
2. Configure API permissions
3. Generate client secret or certificate
4. Grant admin consent (if required)

---

## Common Scopes/Permissions

- `https://api.businesscentral.dynamics.com/.default`
- `https://graph.microsoft.com/.default`

---

## OAuth 2.0 Flow

```text
Client → Entra ID → Access Token → BC API
```
