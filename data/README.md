# Synthetic source data

All names, firms, contact details, identifiers, and transactions are synthetic demo fixtures. Do not contact the addresses or phone numbers. Preserve identifiers and postal codes as text when loading.

| File | Rows | Grain |
|---|---:|---|
| `salesforce_contacts_import.csv` | 148 | Contact import row, including deliberate duplicates |
| `discovery_advisors.csv` | 158 | Vendor advisor profile |
| `sales_feed_2026.csv` | 2,012 | Fund transaction |

## Salesforce contact import

The CSV uses **Data Import Wizard labels**, not Salesforce API names. Salesforce generates Contact and Account IDs during import.

| Columns | Meaning / mapping |
|---|---|
| `First Name`, `Last Name` | Contact name -> `FirstName`, `LastName` |
| `Title`, `Email`, `Phone` | Contact details -> same API names |
| `Mailing Street`, `Mailing City` | Address -> `MailingStreet`, `MailingCity` |
| `Mailing State/Province`, `Mailing Zip/Postal Code`, `Mailing Country` | Address -> `MailingState`, `MailingPostalCode`, `MailingCountry` |
| `CRD Number` | Industry advisor identifier -> custom text field `CRD_Number__c` |
| `Account Name` | Firm to create/link as Account; Contact stores its generated `AccountId` |

`Golden_Client_ID__c` is intentionally absent from the CSV: the notebook/write-back fills it. Preserve all 148 contacts, including nicknames and duplicates; import deduplication can change the demo totals.

## Discovery Data advisors

| Columns | Meaning |
|---|---|
| `DD_Rep_ID`, `Rep_CRD` | Vendor row identifier and advisor CRD |
| `First_Name`, `Middle_Initial`, `Last_Name`, `Title` | Profile name and role |
| `Firm_Name`, `Firm_CRD` | Firm name and firm-level CRD (not the advisor CRD) |
| `Channel`, `Registration_Type`, `Licenses` | Distribution and registration classifications |
| `Branch_Address`, `Branch_City`, `Branch_State`, `Branch_ZIP` | Branch address |
| `Business_Phone`, `Business_Email` | Vendor contact details |
| `AUM_USD_Millions`, `Years_In_Industry`, `Last_Updated` | Profile enrichment; AUM is USD millions, update is an ISO date |

The notebook consumes a subset: `Firm_CRD`, `Registration_Type`, `Licenses`, and `Last_Updated` are retained in bronze but not used in matching.

## Fund sales feed

| Columns | Meaning |
|---|---|
| `Trade_ID`, `Trade_Date` | Transaction ID and ISO trade date in 2026 |
| `Rep_Name`, `Rep_CRD` | Advisor name as sent (`LAST, FIRST`, uppercase) and optional CRD |
| `Firm_Name`, `Branch_ZIP`, `Territory` | Distributor firm, ZIP, and sales territory |
| `Fund_Name`, `Share_Class` | Product and share class |
| `Transaction_Type`, `Amount_USD` | Purchase/redemption and positive transaction amount in USD |

The notebook signs redemptions negative to derive `net_amount_usd`. It groups trades into rep identities using cleaned name, CRD, firm, and ZIP: **2,012 trades are not 2,012 advisor source records**.

## Deliberate data-quality issues

- Salesforce has nicknames, missing CRDs, and 20 extra duplicate contacts across 19 golden advisors.
- Firm names vary in spelling, punctuation, and abbreviations across sources; phone and address formats also vary.
- Sales names arrive uppercase and comma-separated; **394 of 2,012 trades (19.6%)** have no CRD.
- Similar names and feed-only reps create four baseline review items. Do not silently drop them or assign all trades automatically.
- With defaults and no steward decisions, the notebook standardizes 537 source identities across the three sources. See [expected results](../docs/run-of-show.md#expected-results).
