# Setup guide

Use synthetic data in a disposable Salesforce Developer Edition org. Configure authentication only through Salesforce/Fabric managed connections. Never commit credentials, org/tenant IDs, org URLs, or connection strings.

## Numbered setup

1. **Salesforce Developer Edition.** Create Contact custom **Text** fields `Golden_Client_ID__c` and `CRD_Number__c` (text length 100 is sufficient). Import `data/salesforce_contacts_import.csv` using the **Data Import Wizard**, mapping `CRD Number` to `CRD_Number__c` and `Account Name` to the related firm Account. Enable creation/linking of Accounts as required. Keep intentional duplicates: review duplicate rules and import matching settings in the disposable org, and confirm **148 contacts** imported. Do not deduplicate on email/name or require unique CRDs/golden IDs. Salesforce generates `Id` and `AccountId`; the CSV headers are wizard labels, not API names.

2. **Fabric workspace and lakehouse.** Use paid F2+ capacity for Copilot/data-agent features and verify tenant AI settings and region support. Create a lakehouse named **`Salesforce_Ingestion`** and attach it as the notebook's default lakehouse. Use `dbo` as the default schema where lakehouse schemas are enabled.

3. **Ingest Salesforce.** Create pipeline **`Salesforce_pipeline`** with two Copy activities, **overwrite** mode:

   | Salesforce object | Lakehouse table | Required details |
   |---|---|---|
   | `Contact` | `bronze_sf_contact` | Include `Id`, `FirstName`, `LastName`, `AccountId`, `CRD_Number__c`, plus title, email, phone, and mailing fields |
   | `Account` | `bronze_sf_account` | Include `Id`, `Name` |

   Use Salesforce **API names** and a connection user with read access to these fields. Initially run ingestion without write-back.

4. **Load vendor and trade files.** Upload `data/discovery_advisors.csv` and `data/sales_feed_2026.csv` to lakehouse **Files**, then load as **`bronze_discovery_advisor`** and **`bronze_sales_feed`**. Preserve CSV headers; load identifiers/CRDs/ZIPs as strings, ISO dates as dates or strings, and amounts as numeric. Quoted commas in `Rep_Name` must remain in one column. Confirm 158 vendor rows and 2,012 trades.

5. **Run matching.** Import `notebooks/light_mdm_advisor_matching.ipynb`, attach the default lakehouse, and **Run all**. With an empty decision table it creates:

   | Type | Tables |
   |---|---|
   | Business rules | `mdm_match_rules`, `mdm_nickname_map`, `mdm_steward_decisions` |
   | Matched outputs | `silver_advisor_record`, `gold_golden_advisor`, `gold_fact_sales` |
   | Operations | `mdm_review_queue`, `gold_sf_contact_writeback` |

   The code uses pandas/Python on the driver for matching and Spark for table I/O. It overwrites output tables but retains existing rules and decisions. Compare Step 7 with the [baseline](run-of-show.md#expected-results); save a rehearsal result before proceeding.

6. **Write back to Salesforce.** Add a notebook activity after both bronze copies succeed, then a Copy activity after the notebook succeeds: source **`gold_sf_contact_writeback`**, sink **Salesforce `Contact`**, behavior **Upsert**, **External ID field = `Id`**, **Ignore null values = on**. Map only `Id`, `Golden_Client_ID__c`, and `CRD_Number__c` to the same API fields. The `Id` values come from the original Contact ingestion; verify they are all populated before running.

   **Never upsert on `Golden_Client_ID__c`: duplicate contacts share it.** This updates existing contact rows; it does not merge/delete Salesforce contacts or create the advisors absent from Salesforce. Confirm connector permissions and the `Id` configuration in your tenant before rehearsal.

7. **Freeze the "before."** Run this **Spark SQL** in a notebook attached to `Salesforce_Ingestion` (not the read-only lakehouse SQL analytics endpoint), once after initial ingestion:

   ```sql
   CREATE OR REPLACE TABLE dbo.demo_before_sf_contact AS
   SELECT * FROM dbo.bronze_sf_contact;
   ```

   In a lakehouse without schemas, omit `dbo.`. Do not rerun this statement during the demo. **During demos rerun only the notebook, never the whole pipeline**: it would overwrite bronze with already-enriched Salesforce data. Execute the write-back Copy activity separately when demonstrating it.

8. **Semantic model.** Create **`Advisor_model_SF`** in **Direct Lake** over `gold_golden_advisor`, `gold_fact_sales`, and `mdm_review_queue`. Relate advisors (one) to facts (many) on `golden_advisor_id`, single-direction filtering. Keep the queue separate unless you deliberately model its source-record grain. Add explicit measures for net sales, unresolved net sales, and advisor counts; include unmatched trades in total net sales. Configure date handling and use **2026-12-01** as the as-of date for the quiet-advisor showcase. Model definitions/reports are created during setup, not supplied here.

9. **Steward app and shared decisions.** Create Fabric SQL database **`MDM_Stewardship`** and run [the T-SQL DDL](../sql/create_mdm_steward_decisions.sql) on its **writable SQL database**. Build a steward app (for example with GitHub Copilot) that reads the queue, validates MERGE targets against existing golden IDs, and inserts/updates one current decision per `record_key` in SQL. `MERGE`, `NEW`, and `REJECT` have different meanings; only the documented demo decision recipe yields 171 advisors.

   SQL database [automatically mirrors supported tables into OneLake](https://learn.microsoft.com/en-us/fabric/database/sql/mirroring-overview). Wait for the decision table to appear, then create a **Tables shortcut** in `Salesforce_Ingestion` to that mirrored table named **`mdm_steward_decisions`**. The first notebook run already created a local Delta table with that name: before creating the shortcut, back up any decisions and rename the local table to `mdm_steward_decisions_local_backup` using Spark SQL `ALTER TABLE mdm_steward_decisions RENAME TO mdm_steward_decisions_local_backup`. Migrate any saved decisions into SQL deliberately; do not keep two active decision stores.

   After an app decision, wait for mirroring, verify it through the shortcut, then rerun the notebook. Its `CREATE TABLE IF NOT EXISTS` leaves the existing shortcut alone; it only reads decisions during normal runs. **Do not run Step 8's optional `steward_decide`/reset blocks against the shortcut**: they append/delete Delta data and belong only to the initial local-table demo. Write decisions and resets through the SQL database instead. Rules/nicknames remain lakehouse Delta tables.

10. **Fabric data agent.** Create an agent with three logical sources: the semantic model, lakehouse, and the SQL database's **mirrored analytics data**. Use the supported mirrored-database surface in your tenant, not a promise of direct operational SQL access. If that source is not selectable, expose decisions through the lakehouse shortcut and use two physical sources until supported. Select only relevant tables, then paste your completed configuration from [data-agent/](../data-agent/agent_instructions.md). These files are **placeholders**. Rehearse both showcase questions, fix the as-of date, publish, and confirm each demo user's permissions. See [supported data-agent sources](https://learn.microsoft.com/en-us/fabric/data-science/how-to-create-data-agent).

## Ready-to-present checks

| Check | Expected |
|---|---|
| Notebook Step 7, no decisions | 168 advisors; 4 queue records; 2,001 matched trades |
| Salesforce write-back | Same 148 contacts; duplicate contacts share golden IDs |
| Shared decision path | App write -> SQL -> mirrored shortcut -> notebook -> changed queue |
| Baseline preservation | No full pipeline rerun; frozen table remains unchanged |
| Agent permissions | Tested as the presenting user; no broader raw-table access assumed from model RLS |

Reset in the disposable environment by clearing **only demo decisions in the authoritative SQL table**, waiting for mirroring, and rerunning the notebook. Do not reimport duplicate contacts or overwrite the frozen snapshot.
