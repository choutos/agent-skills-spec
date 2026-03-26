# Acme API Schema Reference

## File Object

```json
{
  "id": 42,
  "name": "document.pdf",
  "type": "file",
  "size": 1048576,
  "mime_type": "application/pdf",
  "created_at": "2026-01-15T10:30:00Z",
  "updated_at": "2026-01-15T10:30:00Z",
  "parent_id": 1,
  "path": "/documents/document.pdf"
}
```

## Directory Object

```json
{
  "id": 5,
  "name": "documents",
  "type": "directory",
  "children_count": 12,
  "created_at": "2026-01-10T08:00:00Z",
  "parent_id": 1
}
```

## Error Response

```json
{
  "result": "error",
  "error": {
    "code": "not_found",
    "description": "File not found"
  }
}
```

## Pagination

List endpoints accept `?page=1&per_page=50` (max 100 per page).

Response includes:
```json
{
  "result": "success",
  "data": [...],
  "pages": {
    "current": 1,
    "total": 5,
    "per_page": 50
  }
}
```
