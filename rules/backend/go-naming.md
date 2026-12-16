---
paths:
  - "**/*.go"
---

# Go naming

Prefer full, descriptive names for variables, parameters and struct fields, so the code
reads without Go fluency.

A variable is never named after an imported package or a built-in type, because it would
shadow it for the rest of the scope. Check the imports before expanding; where the full
word is taken, keep the short form or qualify the name.

## Expand

| Instead of | Write |
|---|---|
| `req`, `resp`, `msg`, `buf` | `request`, `response`, `message`, `buffer` |
| `svc`, `repo` | `service`, `repository` |
| `w`, `r` in an HTTP handler | `responseWriter`, `request` |
| `c` in a Gin handler | `ginContext` |
| `db` | `database` or `databaseConnection`; `databaseConnection` where a `database` package is imported |
| `cfg` | `config` or `appConfig`; `appConfig` where a `config` package is imported |

## Keep short

Expanding these breaks the code or fights universal Go idiom.

| Name | Why |
|---|---|
| `ctx` | `context` shadows the package |
| `err` | `error` shadows the built-in type; a descriptive name (`fetchError`, `connectionError`) is fine, and is how several errors in one scope are told apart |
| `id` | a word, not an abbreviation |
| a receiver (`s`, `h`) | Go keeps receivers to one or two letters; expand the receiver's type (`svc` to `service`), not its name |

```go
// Not: func (h *Handler) GetAll(c *gin.Context) { cards, err := h.svc.GetAll(c.Request.Context()) }
func (h *Handler) GetAll(ginContext *gin.Context) {
    cards, err := h.service.GetAll(ginContext.Request.Context())
}
```
