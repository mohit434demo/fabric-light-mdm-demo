-- T-SQL: run in the Salesforce_Ingestion lakehouse SQL analytics endpoint.
-- Before: original Salesforce spellings and duplicate contact rows.
-- bronze_sf_contact remains the baseline only if the pipeline has not been rerun.
SELECT Id, FirstName, LastName, Email, CRD_Number__c, AccountId
FROM dbo.bronze_sf_contact
WHERE LastName = 'Morgan'
ORDER BY FirstName, Id;

-- After: source lineage, shared golden ID, and match evidence.
SELECT source, source_id, first_name, last_name, firm_name,
       golden_advisor_id, match_rule, match_score, match_status
FROM dbo.silver_advisor_record
WHERE last_name = 'Morgan'
ORDER BY golden_advisor_id, source, source_id;

-- For a permanently frozen comparison, query dbo.demo_before_sf_contact
-- instead of bronze_sf_contact after creating the snapshot in Spark (setup step 7).
