---
name: strix-code-review
description: Review the course application's Python, SQL, templates, configuration and Docker files for security problems, with source-level evidence and false-positive checks.
---

# Strix Code Review

Do not modify the target. Read the source and validate every candidate before reporting it.

## What to check

1. Map the Flask routes, user-controlled values, database operations, templates, session storage and Docker boundary.
2. For SQL, separately check values and identifiers:
   - values must reach Psycopg through placeholders;
   - table and column names must be restricted by allowlists and composed with `sql.Identifier`;
   - do not report safe Psycopg composition merely because SQL is built dynamically.
3. Check authentication and sessions: credential handling, cookie flags, logout, expiration, storage of database passwords, brute-force resistance and authorization before every protected route.
4. Check redirects by proving whether the user can control the destination host. A checked table name used only as a query parameter is not an open redirect.
5. Check templates for stored or reflected XSS, paying attention to Jinja autoescaping and any use of `safe`.
6. Check error handling and logs for leaked credentials, database messages or implementation details.
7. Check Docker and configuration for exposed ports, root execution, development server use and committed secrets. Interpret `0.0.0.0` together with the Compose port binding.
8. If you are sure abount findings then give a PoC as curl request

## Validation

- Cite a relative file path and exact line for both the input and dangerous operation.
- Identify existing validation or other protection before assigning severity.
- Use safe, non-destructive checks. Do not change database data or application files.
- File a vulnerability only when the code demonstrates a realistic path and impact.
- Keep unconfirmed ideas as notes or coverage gaps, not findings.
