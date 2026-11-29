# Input schema version 1

Created by Dewald.

The UTF-8 JSON envelope must have exactly `schema_version: 1` and `records`, an array of 1–10,000 objects. Maximum input size: 2 MiB. Duplicate keys and nonstandard numeric constants are rejected. Dates must include timezone offsets. Use JSON `null` for explicitly unknown observations where allowed; never the string `"null"`.

Optional boolean/null: unique_permissions, parent_reviewed, broad_principal, external_sharing, item_scope_complete. Broad access and external sharing are human-reviewed input flags, not inferred from names. Inheritance is not a complete effective-access calculation.

Minimal worked example: [synthetic.json](fixtures/synthetic.json). These are reconstructed states, not exported incident data. Keep capture timestamps and record-number mappings in your private evidence system. Reconcile scope, collection context and capture time before comparing records. Do not put names, addresses, domains, identifiers, raw logs, tokens or connection strings in input files intended for sharing.

Output schema: `schema_version`, `tool_version`, `mode`, `as_of`, `results`, `limitations`. Each result has a one-based `record_number` and `findings`; each finding has stable `code`, `severity` (info/unknown/warning/high), and fixed `explanation`. Additional diagnostic fields are described by the source and example output. The report intentionally excludes source identities.
