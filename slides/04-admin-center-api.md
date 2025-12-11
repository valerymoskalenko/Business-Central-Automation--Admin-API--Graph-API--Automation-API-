# Admin Center API

---

## Purpose

Programmatic access to Business Central Admin Center functionality

---

## Capabilities

| Category | Operations |
|----------|------------|
| **App Management** | Install, update, uninstall apps |
| **Environments** | Create, copy, delete, rename |
| **Database Export** | Export database for backup |
| **Sessions** | View and terminate user sessions |
| **Updates** | Reschedule update windows |
| **Telemetry** | Configure Application Insights |
| **Notifications** | Manage notification recipients |
| **Support** | Set support contact info |

---

## Documentation

### [Admin Center API](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api)

- Location
- Authenticate using service-to-service Microsoft Entra apps (Client Credentials Flow)
  - Getting an Access Token with Client Credentials Flow
  - Calling Business Central administration center API OAuth2Flows
- Setting up Microsoft Entra ID based authentication (Authorization Code Flow)
  - Getting an access token with Authorization Code Flow
- Error Format
- Related information

### [App Management](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_app_management)

- Important Information before you get started
  - End-User License Agreement and Terms of Use for Installing an App
  - Required In-Product Permissions for Installing and Uninstalling Apps
- Install an App
- Uninstall an App
- Get uninstall requirements
- Get Installed Apps
- Get Available App Updates
- Update an App
- Cancel a scheduled app update
- Get App Operations
- Create alerts using Azure Logic Apps and Power Automate
- Related information

### [Available Applications](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_available_applications)

- Applications and corresponding Countries/regions with Rings
- Ring details with versions
- Related information

### [Environments](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environments)

- Get environments and get environments by application family
- Get environment by application family and name
- Create new environment
- Copy environment
- Delete environment
- Recover environment
- Rename environment
- Restore environment
- Get available restore periods
- Link Power Platform environment
- Unlink Power Platform environment
- Get used storage of an environment by application family and name
- Get used storage for all environments
- Get allowed quotas
- Get environment operations
- Get operations on all environments
- Related information

### [Environment Database Export](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environment_database_export)

- Required in-product permissions for exporting an environment database
- Get export metrics
- Start environment database export
- Get export history
- Case-invariant blocked environment names
- Related information

### [Environment Outage Reporting](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environment_outage_reporting)

- Get outage types
- Get outage questions
- Get reported outages
- Report outage
- Related information

### [Transfer Environments](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environmenttransfer)

- Request an environment transfer
- Accept an incoming environment transfer
- Cancel a pending outgoing transfer
- Get list of outgoing transfers
- Get list of incoming transfers from the specified Microsoft Entra tenant
- Related information

### [Environment Settings](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_environment_settings)

- Get update settings
- Get time zones for update settings
- Set update settings
- Set Application Insights key
- Get security group
- Set security group
- Clear security group
- Get partner access settings
- Set partner access settings
- Get access with Microsoft 365 licenses
- Set access with Microsoft 365 licenses
- Set app update cadence for environment
- Related information

### [Notifications](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_notifications)

- Get notification recipients
- Create notification recipient
- Delete notification recipient
- Get notification settings
- Related information

### [Manage Updates](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_reschedule_updates)

- Get updates
- Select target version for next environment update
- Cancel running update
- Related information

### [Session Management](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_session_management)

- Get active sessions
- Get session details
- Stop and delete a session
- Related information

### [Support Settings](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_support_settings)

- Get support contact
- Set support contact
- Related information

### [Telemetry](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api_telemetry)

- Get environment telemetry
- Related information

---

## Base URL

```text
https://api.businesscentral.dynamics.com/admin/v2.28
```

---

## Additional Resources

🔗 [Admin Center API](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/administration-center-api)

🔗 [GitHub Samples](https://github.com/microsoft/BCTech/tree/master/samples/AdminCenterApi)
