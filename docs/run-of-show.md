# Run of show: 60 minutes

## Rehearsal

Complete [setup](setup-guide.md), populate the data-agent placeholders, and prepare your own slides, app, and model. Keep the original bronze tables and frozen snapshot unchanged. Start with empty steward decisions and baseline outputs. Use **2026-12-01** as the explicit as-of date for Q2, not today's date.

| Minutes | Show | Message |
|---|---|---|
| 0-5 | Slides: problem, architecture, ownership | Three sources disagree; business owns trust |
| 5-10 | `Salesforce_pipeline` and Copy activity mappings | Explain ingestion; use a prerecorded/rehearsal run, **do not rerun the whole pipeline** |
| 10-13 | "Before" Morgan query in `sql/demo_queries.sql` | Duplicate contacts and incomplete IDs |
| 13-22 | Notebook Steps **3, 5, 7** | Cleanup, survivorship, duplicates, and dollar-prioritized review |
| 22-25 | Data Wrangler on `bronze_sales_feed` | Business-friendly cleanup, without modifying bronze or matching logic |
| 25-30 | Run write-back Copy only; show Salesforce list view | Golden ID + CRD; same contact rows, no destructive CRM merge |
| 30-38 | `Advisor_model_SF` / self-service BI | One definition of net sales; resolved vs on-hold trades |
| 38-46 | Steward app; decide four queue items; rerun notebook | Business decisions feed the next matching run |
| 46-55 | Fabric data agent: Q1 and Q2 below | Ask business questions across trusted data |
| 55-60 | Wrap-up | IT builds the platform; business owns rules and decisions |

For Data Wrangler, add a **new demo-only cell**, then open the pandas frame in Data Wrangler:

```python
df_sales = spark.read.table("bronze_sales_feed").toPandas()
```

Copilot prompt: **"Split Rep_Name into last and first name, trim whitespace, use proper case, and add Rep_Full_Name in first-last order."** Preview the result; do not overwrite bronze or insert the generated transformation into the MDM code.

## Expected results

These are **supplied demo acceptance targets**, reproduced locally using the unchanged Python matching functions, the CSVs, default rules, no decisions, and surrogate Salesforce Contact/Account IDs. This is not a recorded deployed Fabric/Salesforce run; confirm after import because contact deduplication and changed source rows can alter results.

| Metric | Baseline target |
|---|---:|
| Standardized advisor source identities | 537 |
| Golden advisors | 168 |
| Golden advisors in Salesforce / not in Salesforce | 128 / 40 |
| Extra duplicate Salesforce records / affected advisors | 20 / 19 |
| Salesforce contact CRDs filled from Discovery | 27 |
| Trades matched | 2,001 of 2,012 |
| Review queue | 4 items |
| Net sales on hold | $761,844 |
| Total net sales, including on hold | $113.5M |
| Net sales attributed to advisors not in Salesforce | $40.5M |

**Steward decision recipe:** MERGE the item whose reason is `Two close candidates` into its `suggested_golden_id`; mark the other three items NEW. After all four decisions are visible through the shortcut and the notebook reruns: **171 advisors, 0 queue items, $0 on hold**. Arbitrary MERGE/NEW/REJECT choices do not guarantee that total. The app writes to SQL; do not use notebook append/delete demo blocks on a shortcut.

## Showcase data-agent questions

| Question | Baseline expectation and interpretation |
|---|---|
| **Q1:** "Which advisors sold more than $1M this year but aren't in Salesforce, and who at their firm do we already have in Salesforce?" | **6 advisors, ~$35.2M** in 2026 net sales. Use `in_salesforce = false`, sum matched net sales by golden ID, and find existing Salesforce advisors through a normalized firm key from silver; raw firm spellings differ. |
| **Q2:** "Which advisors in Salesforce have gone quiet for more than 90 days, how much had they sold before, and do any have duplicate Salesforce records?" | **20 advisors, ~$10.2M**, **4 with duplicates**, **as of 2026-12-01**. Quiet = last trade strictly earlier than as-of minus 90 days; require at least one prior trade. Sum historical net sales before the as-of date and use `salesforce_duplicate_count > 0`. |

Tell the agent the as-of date and 2026 trade window explicitly. The CSVs extend beyond the fixed as-of date; restrict Q2 trade history to dates before 2026-12-01, rather than letting future trades influence "gone quiet." Local rehearsal of the supplied data yields the stated quiet set under that cutoff. Rehearse both questions after decisions too; do not promise unchanged totals after modifying rules or data.
