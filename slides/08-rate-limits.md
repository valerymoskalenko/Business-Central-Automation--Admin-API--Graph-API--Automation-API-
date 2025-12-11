# Rate Limits & Best Practices

---

## API Throttling

Business Central APIs have rate limits to ensure fair usage

---

## Limits

| Limit Type | Value |
|------------|-------|
| Requests per minute | ~6,000 |
| Concurrent requests | ~5 |
| Request timeout | 10 minutes |

*Limits may vary and are subject to change*

---

## HTTP 429 - Too Many Requests

When throttled, you'll receive:

```http
HTTP/1.1 429 Too Many Requests
Retry-After: 30
```

---

## Best Practices

✅ Implement exponential backoff  
✅ Respect `Retry-After` header  
✅ Use batch operations when available  
✅ Cache responses where appropriate  
✅ Use webhooks instead of polling  

---

## Documentation

🔗 [OData Request Limits](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/webservices/web-service-limits)
