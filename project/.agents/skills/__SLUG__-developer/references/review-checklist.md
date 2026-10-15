# Review Risk Checklist

Select by the diff; do not turn every item into a finding.

| Area | Concrete risks to investigate |
| --- | --- |
| Contracts | <!-- changed routes, wire formats, status/error behavior, client compatibility --> |
| Authorization | <!-- missing checks, role confusion, UI-only enforcement --> |
| Data | <!-- migrations, historical data visibility, transactions, duplicates --> |
| Boundaries | <!-- layer violations specific to this repository --> |
| Configuration | <!-- defaults outside settings, missing docs/env updates --> |
| Verification | <!-- missing regression case at the relevant layer --> |

Use [the context map](../../../../docs/AGENT_WORKFLOW.md#context-map) for authoritative paths and supporting docs.
