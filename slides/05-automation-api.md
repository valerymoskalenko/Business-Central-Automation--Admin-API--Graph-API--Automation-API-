# Automation API

---

## Purpose

Automate administrative tasks within a Business Central environment

---

## Documentation

### [Automation API Overview](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/itpro-introduction-to-automation-apis)

- Create a company
- Upload and apply a RapidStart package
  - Insert RapidStart
  - Upload RapidStart package
  - Import and apply RapidStart package
- Managing users and permission sets
  - Modifying user properties
  - Assign user permissions and user groups
  - Get new users from Office 365
- Handling tenant extensions
  - Installing and uninstalling published add-on extensions
  - Unpublishing an uninstalled app
  - Upload and install a per-tenant extension
  - Insert extension upload
  - Upload extension file
  - Install extension
  - Monitoring extension installation progress
- Handling Feature Management
  - Get a list of available features
  - Activate a feature
  - Deactivate a feature
- Related information

### [Using service-to-service (S2S) authentication](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/automation-apis-using-s2s-authentication)

- Feature availability
- Main usage scenarios
- Business Central on-premises prerequisite
- Set up service-to-service authentication
- Task 1: Register a Microsoft Entra application for authentication to Business Central
- Task 2: Set up the Microsoft Entra application in Business Central
- Calling API and web services OAuth2Flows
- Related information

### [Automation Company](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_automationcompany)

- GET automationCompany
- DELETE automationCompany
- POST automationCompany
- PATCH automationCompany

### [Company](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_company)

- GET company
- Navigation:
  - configurationPackages - Gets the configuration packages of the company
  - automationCompanies - Gets the automation companies of the company
  - extensions - Gets the extensions of the company
  - userGroups - Gets the user groups of the company
  - users - Gets the users of the company
  - userGroupMembers - Gets the user group members of the company
  - userPermissions - Gets the user permissions of the company
  - scheduledJobs - Gets the scheduled jobs of the company
  - permissionSets - Gets the permission sets of the company
  - extensionUpload - Gets the extension upload of the company
  - extensionDeploymentStatus - Gets the extension deployment status of the company

### [Сonfiguration Package](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_configurationpackage)

- Сonfiguration Package: Get, Delete, Create, Update
- Bound Actions:
  - Microsoft.NAV.import - Imports the configuration package
  - Microsoft.NAV.apply - Applies the configuration package

### [Extension](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_extension)

- [Upload Extension](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_extensionupload)
  - Methods: GET, Create, Update extension Upload
  - Bound Actions:
    - Microsoft.NAV.upload - Uploads the extension
- [Get Extension](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_extension)
  - Bound Actions:
    - Microsoft.NAV.install - Installs the extension
    - Microsoft.NAV.uninstall - Uninstalls the extension
    - Microsoft.NAV.uninstallAndDeleteExtensionData - Uninstalls the extension and deletes the tables that contain data owned by the extension
- [Get Deployment Status of Extension](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_extensiondeploymentstatus)

### Feature Management

- [Get Feature Management](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_featuremanagement)
- [Activate feature](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_activate)
- [Deactivate feature](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_deactivate)

### [Permission Set](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_permissionset)

- Methods: GET permissionSet

### [Scheduled Job](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_scheduledjob)

- Methods: GET scheduledJob

### [Security Group](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_securitygroup)

- Methods: GET, DELETE securityGroup
- Navigation:
  - securityGroupMembers - Gets the security group members of the security group
  - userPermissions - Gets the user permissions of the security group

### [Security Group Member](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_securitygroupmember)

- Methods: GET securityGroupMember
- Navigation:
  - user - Gets the user of the security group member

### [User](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_user)

- Methods: GET, Update user
- Bound Actions:
  - Microsoft.NAV.getNewUsersFromOffice365Async - Gets new users from Office 365 asynchronously (schedules a background job)
  - Microsoft.NAV.getNewUsersFromOffice365 - Gets new users from Office 365 synchronously (for delegated admins)
- Navigation:
  - securityGroupMembers - Gets the security group members of the user
  - userPermissions - Gets the user permissions of the user
  - scheduledJobs - Gets the scheduled jobs of the user

### [User Permission](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/resources/dynamics_userpermission)

- Methods: GET, Delete, Create, Update userPermission
- Navigation:
  - user - Gets the user of the user permission
  - permissionSet - Gets the permission set of the user permission
  - automationCompany - Gets the automation company of the user permission

---

## Capabilities

| Entity | Operations |
|--------|------------|
| **Companies** | List, create companies |
| **Users** | Manage BC users |
| **User Groups** | Assign user groups |
| **Permission Sets** | Manage permissions |
| **User Permissions** | Assign permission sets |
| **Extensions** | Install, uninstall extensions |
| **Configuration Packages** | Import/export config packages |
| **Scheduled Jobs** | View scheduled job queue entries |

---

## Base URL

```text
https://api.businesscentral.dynamics.com/v2.0/{tenant}/{environment}/api/microsoft/automation/v2.0
```

---

## Key Difference from Admin API

- **Admin API**: Tenant-level operations (environments, apps)
- **Automation API**: Environment-level operations (users, permissions)

---

## Additional Resources

🔗 [Automation APIs](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/itpro-introduction-to-automation-apis)

🔗 [S2S Authentication](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/automation-apis-using-s2s-authentication)
