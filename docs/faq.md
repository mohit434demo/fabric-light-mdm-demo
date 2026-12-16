# FAQ

## Is this real MDM?

It is **light MDM**: matching, survivorship, steward review, source lineage, and ID write-back. It is not a full enterprise MDM product with comprehensive hierarchy management, reference data, compliance workflows, or production audit controls. Partner MDM tools can integrate with OneLake for more complex requirements.

## Does it scale?

Fabric supplies Spark for scalable ingestion and processing, but **this notebook collects data to pandas and matches in Python on the driver**. Do not call the supplied matcher distributed Spark. At higher volumes, implement distributed blocking/matching, test partition/skew behavior, and benchmark candidate generation and memory use.

## Can it read Salesforce managed-package fields?

The connector can read standard/custom objects and fields, including namespaced managed-package fields, **when exposed through the supported Salesforce APIs and accessible to the connection user**. Use API names and field-level permissions; "any field" is not a guarantee against Salesforce/API/package restrictions. See [Salesforce connector configuration](https://learn.microsoft.com/en-us/fabric/data-factory/connector-salesforce-copy-activity).

## How is security enforced?

Use least-privilege workspace roles, OneLake security/table permissions, and semantic-model RLS/OLS where appropriate. The data agent queries as the signed-in user and does not grant new access. **Model RLS does not automatically protect a separate lakehouse/SQL source**: secure each route independently. Keep credentials in managed connections; never in notebooks, examples, screenshots, or the repo. See [data-agent access requirements](https://learn.microsoft.com/en-us/fabric/data-science/how-to-create-data-agent).

## Pipeline vs Dataflow Gen2 vs notebook?

| Tool | Use here |
|---|---|
| Pipeline | Orchestrate copies, notebook execution, dependencies, and Salesforce write-back |
| Dataflow Gen2 | Low-code Power Query cleanup when that fits the audience and source |
| Notebook | Custom matching, scoring, survivorship, lineage, and review-queue construction |

Data Wrangler is a demo exploration step; it does not replace the notebook's existing cleanup.

## Why not merge duplicates directly in Salesforce?

Write-back preserves all existing Contacts and attaches a shared golden ID. Upsert uses **Contact `Id`**, never the shared golden ID. Actual CRM merge/deletion and creating missing contacts are outside this demo.

## Why doesn't the notebook's steward helper write to the app database?

Its optional Step 8 helper is for the original **local Delta** decisions table. Once that name is a shortcut to SQL's mirrored table, write decisions through the **operational SQL database/app**, wait for mirroring, and rerun. The notebook reads the shortcut; it must not append/delete through it.

## What about Salesforce Data 360 zero-copy?

These are **two directions**, separate from this demo's Salesforce object Copy connector:

| Direction | Status / requirement |
|---|---|
| Data 360 reads OneLake | **Generally available** Zero Copy File Federation; reads supported OneLake tables in place |
| OneLake shortcuts read Data 360 | **Public preview** in Fabric; Salesforce data sharing is **beta**. Enable/provision the **Microsoft OneLake** data share target in the Salesforce org, create a data share, and link it to that target. |

Data 360 entitlement and sharing permissions are separate from the free Developer Edition requirement for the core demo. Confirm availability in the org; a missing target is not fixed by just creating a Fabric shortcut.

Sources checked December 16, 2026: [Salesforce GA announcement and reverse-direction beta](https://www.salesforce.com/blog/activate-microsoft-fabric-onelake-data-salesforce-data-360-zero-copy/) and [Microsoft shortcut prerequisites, preview status, and limitations](https://learn.microsoft.com/en-us/fabric/onelake/shortcuts/create-salesforce-data-360-shortcut). The shortcut currently supports DLOs, not DMOs/calculated insights, and does not preserve Data 360 DLO filters.
