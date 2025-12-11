# API Comparison - Which One to Use?

---

## Decision Matrix

| Scenario | Recommended API |
|----------|-----------------|
| Manage environments | Admin Center API |
| Install/update extensions | Admin Center API |
| Export database | Admin Center API |
| Manage users & permissions | Automation API |
| Import configuration packages | Automation API |
| Read/write business data | Graph API or Custom API |
| Microsoft 365 integration | Graph API |

---

## Scope Comparison

```text
┌─────────────────────────────────────────┐
│           Admin Center API              │  ← Tenant Level
│  ┌───────────────────────────────────┐  │
│  │       Automation API              │  │  ← Environment Level
│  │  ┌─────────────────────────────┐  │  │
│  │  │   Graph / Business APIs     │  │  │  ← Company Level
│  │  └─────────────────────────────┘  │  │
│  └───────────────────────────────────┘  │
└─────────────────────────────────────────┘
```

---

## Authentication

All APIs use **Microsoft Entra ID** OAuth 2.0

Different permission scopes required for each API
