# Light MDM for financial advisors

An end-to-end Microsoft Fabric demo for an asset manager's distribution team: turn three disagreeing advisor sources into one trusted golden record, then put it to work in Salesforce, self-service BI, a steward app, and a Fabric data agent.

**All records are synthetic.** No real customer data or environment configuration is included.

## What the demo shows

- Match advisors by CRD, email, and scored name/firm/ZIP similarity, including nicknames.
- Apply business-owned survivorship rules and route ambiguous matches to a steward.
- Write the golden ID and enriched CRD back to existing Salesforce contacts.
- Find sales opportunities and duplicate records using shared business definitions.

![Light MDM architecture: sources, ingestion, OneLake bronze/silver/gold, consumption, and Salesforce write-back](docs/architecture.png)

**Flow:** Pipeline -> Bronze -> MDM notebook -> Silver/Gold -> Write-back to Salesforce -> Semantic model / Steward app / Data agent.

## Three sources

| Source | Included file | Deliberate issues |
|---|---|---|
| Salesforce contacts | [salesforce_contacts_import.csv](data/salesforce_contacts_import.csv) | Duplicates, nicknames, missing CRDs, inconsistent firm names |
| Discovery Data vendor extract | [discovery_advisors.csv](data/discovery_advisors.csv) | Different firm spellings and profile/contact values |
| Fund sales feed | [sales_feed_2026.csv](data/sales_feed_2026.csv) | Uppercase `LAST, FIRST` names; about 20% of trades lack a CRD |

Salesforce Accounts are created/linked during the contact import and ingested separately. See the [data dictionary](data/README.md).

## Business vs technical roles

| Technical / IT | Business / data stewards |
|---|---|
| Build and operate the pipeline, notebook, semantic model, app, and connections | Own match thresholds, nickname mappings, source priorities, and steward decisions |
| Implement access controls and monitor runs | Own the questions, definitions, and acceptance of results |

The notebook seeds `mdm_match_rules`, `mdm_nickname_map`, and `mdm_steward_decisions`; changing rules does not require rewriting the matching code.

## Prerequisites

- A Microsoft Fabric workspace on **paid F2+ capacity** for Copilot/data-agent features, with appropriate tenant settings, permissions, and regional availability. A trial capacity does not satisfy the Copilot requirement. See [Copilot requirements](https://learn.microsoft.com/en-us/fabric/fundamentals/copilot-enable-fabric).
- A free [Salesforce Developer Edition](https://developer.salesforce.com/signup) org with API access and permission to create Contact fields and import records.
- Power BI authoring/sharing licenses as applicable, and permission to create a Fabric SQL database.

## Quick start

1. Follow the [setup guide](docs/setup-guide.md) to import contacts, land bronze tables, and run the notebook.
2. Configure write-back, the Direct Lake model, and the stewardship decision shortcut.
3. Fill in the [data-agent placeholders](data-agent/agent_instructions.md) before presenting.
4. Rehearse the [60-minute run of show](docs/run-of-show.md), including the expected results and fixed demo date.

The supplied baseline is **537 source identities -> 168 golden advisors**, with four review items. These totals were reproduced by executing the notebook's unchanged Python matching functions locally with surrogate Salesforce IDs; a deployed Fabric/Salesforce run is still required. [Expected results and caveats](docs/run-of-show.md#expected-results) distinguish the demo targets from deployment verification.

## Repository map

| Folder | Contents |
|---|---|
| `data/` | Three synthetic CSVs and column definitions |
| `notebooks/` | Fabric PySpark notebook; outputs cleared |
| `sql/` | Stewardship table DDL and before/after queries |
| `data-agent/` | Instructions and example-query placeholders to complete |
| `docs/` | Architecture, setup, run of show, and FAQ |

Pipeline definitions, semantic-model measures, the steward app, and presentation slides are not included; the setup guide describes what to create. Keep credentials and environment identifiers in managed connections, never in this repository.

## License

[MIT](LICENSE).
