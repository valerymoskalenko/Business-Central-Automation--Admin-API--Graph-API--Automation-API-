# Microsoft Graph API for Business Central

---

## Purpose

Access Business Central data through Microsoft Graph (Beta)

---

## Available Entities

- Companies
- Customers
- Vendors
- Items
- Sales Orders / Invoices
- Purchase Orders / Invoices
- G/L Entries
- Journals
- Accounts
- And more...

---

## Base URL

```text
https://graph.microsoft.com/beta/financials/companies
```

---

## Status

⚠️ **Beta / Preview** - Not recommended for production use

---

## When to Use

- Integration with Microsoft 365 ecosystem
- Power Platform connectors
- Unified API experience across Microsoft services

---

## Documentation

### [Dynamics 365 BC in Graph](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-graph-reference?view=graph-rest-beta)

- Authorization with Azure AD v2.0 and bearer tokens.
- Common Business Central scenarios (customers, vendors, aging, etc.).
- Environment requirements (Production environment in the Admin Center).
- Links to overview docs and Graph Explorer.

### [Account](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-account?view=graph-rest-beta)

- Methods:
  - GET account - Read a G/L account.

### [Aged Accounts Payable](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-agedaccountspayable?view=graph-rest-beta)

- Methods:
  - GET agedAccountsPayable - Read vendor aging balances.

### [Aged Accounts Receivable](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-agedaccountsreceivable?view=graph-rest-beta)

- Methods:
  - GET agedAccountsReceivable - Read customer aging balances.

### [Company](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-companies?view=graph-rest-beta)

- Methods:
  - GET company - Read a Business Central company.

### [Company Information](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-companyinformation?view=graph-rest-beta)

- Methods:
  - GET companyInformation - Read company profile and contact details.
  - PATCH companyInformation - Update company profile data.

### [Country / Region](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-countriesregions?view=graph-rest-beta)

- Methods:
  - GET countryRegion - Read a country/region definition.
  - POST countryRegion - Create a country/region.
  - PATCH countryRegion - Update a country/region.
  - DELETE countryRegion - Delete a country/region.

### [Currency](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-currencies?view=graph-rest-beta)

- Methods:
  - GET currency - Read a currency definition.
  - POST currency - Create a currency.
  - PATCH currency - Update a currency.
  - DELETE currency - Delete a currency.

### [Customer](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-customer?view=graph-rest-beta)

- Methods:
  - GET customer - Read a customer.
  - POST customer - Create a customer.
  - PATCH customer - Update a customer.
  - DELETE customer - Delete a customer.

### [Customer Payment](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-customerpayment?view=graph-rest-beta)

- Methods:
  - GET customerPayment - Read a customer payment line.
  - POST customerPayment - Create a customer payment line.
  - PATCH customerPayment - Update a customer payment line.
  - DELETE customerPayment - Delete a customer payment line.

### [Customer Payment Journal](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-customerpaymentsjournal?view=graph-rest-beta)

- Methods:
  - GET customerPaymentsJournal - Read a customer payment journal batch.
  - POST customerPaymentsJournal - Create a customer payment journal batch.
  - PATCH customerPaymentsJournal - Update a customer payment journal batch.
  - DELETE customerPaymentsJournal - Delete a customer payment journal batch.

### [Dimension](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-dimension?view=graph-rest-beta)

- Methods:
  - GET dimension - Read a dimension definition.

### [Dimension Value](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-dimensionvalue?view=graph-rest-beta)

- Methods:
  - GET dimensionValue - Read a dimension value.

### [Employee](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-employee?view=graph-rest-beta)

- Methods:
  - GET employee - Read an employee.
  - POST employee - Create an employee.
  - PATCH employee - Update an employee.
  - DELETE employee - Delete an employee.

### [General Ledger Entry](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-generalledgerentries?view=graph-rest-beta)

- Methods:
  - GET generalLedgerEntry - Read a general ledger entry.

### [Item Category](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-itemcategories?view=graph-rest-beta)

- Methods:
  - GET itemCategory - Read an item category.
  - POST itemCategory - Create an item category.
  - PATCH itemCategory - Update an item category.
  - DELETE itemCategory - Delete an item category.

### [Item](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-item?view=graph-rest-beta)

- Methods:
  - GET item - Read an item.
  - POST item - Create an item.
  - PATCH item - Update an item.
  - DELETE item - Delete an item.

### [Journal](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-journal?view=graph-rest-beta)

- Methods:
  - GET journal - Read a general journal batch.
  - POST journal - Create a general journal batch.
  - PATCH journal - Update a general journal batch.
  - DELETE journal - Delete a general journal batch.

### [Journal Line](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-journalline?view=graph-rest-beta)

- Methods:
  - GET journalLine - Read a journal line.
  - POST journalLine - Create a journal line.
  - PATCH journalLine - Update a journal line.
  - DELETE journalLine - Delete a journal line.

### [Payment Method](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-paymentmethods?view=graph-rest-beta)

- Methods:
  - GET paymentMethod - Read a payment method.
  - POST paymentMethod - Create a payment method.
  - PATCH paymentMethod - Update a payment method.
  - DELETE paymentMethod - Delete a payment method.

### [Payment Terms](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-paymentterms?view=graph-rest-beta)

- Methods:
  - GET paymentTerm - Read a payment terms definition.
  - POST paymentTerm - Create a payment terms definition.
  - PATCH paymentTerm - Update a payment terms definition.
  - DELETE paymentTerm - Delete a payment terms definition.

### [Shipment Method](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-shipmentmethods?view=graph-rest-beta)

- Methods:
  - GET shipmentMethod - Read a shipment method.
  - POST shipmentMethod - Create a shipment method.
  - PATCH shipmentMethod - Update a shipment method.
  - DELETE shipmentMethod - Delete a shipment method.

### [Tax Area](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-taxarea?view=graph-rest-beta)

- Methods:
  - GET taxArea - Read a tax area.
  - POST taxArea - Create a tax area.
  - PATCH taxArea - Update a tax area.
  - DELETE taxArea - Delete a tax area.

### [Tax Group](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-taxgroups?view=graph-rest-beta)

- Methods:
  - GET taxGroup - Read a tax group.
  - POST taxGroup - Create a tax group.
  - PATCH taxGroup - Update a tax group.
  - DELETE taxGroup - Delete a tax group.

### [Unit of Measure](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-unitsofmeasure?view=graph-rest-beta)

- Methods:
  - GET unitOfMeasure - Read a unit of measure.
  - POST unitOfMeasure - Create a unit of measure.
  - PATCH unitOfMeasure - Update a unit of measure.
  - DELETE unitOfMeasure - Delete a unit of measure.

### [Vendor](https://learn.microsoft.com/en-us/graph/api/resources/dynamics-vendor?view=graph-rest-beta)

- Methods:
  - GET vendor - Read a vendor.
  - POST vendor - Create a vendor.
  - PATCH vendor - Update a vendor.
  - DELETE vendor - Delete a vendor.
