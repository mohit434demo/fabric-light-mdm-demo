-- Run against the writable Fabric SQL database MDM_Stewardship,
-- not a lakehouse or mirrored SQL analytics endpoint.
IF OBJECT_ID(N'dbo.mdm_steward_decisions', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.mdm_steward_decisions
    (
        record_key        varchar(200) NOT NULL,
        decision          varchar(6) NOT NULL,
        golden_advisor_id varchar(100) NULL,
        decided_by        nvarchar(200) NOT NULL,
        decided_at        datetime2(6) NOT NULL
            CONSTRAINT DF_mdm_steward_decisions_decided_at DEFAULT SYSUTCDATETIME(),
        note              nvarchar(2000) NULL,
        CONSTRAINT PK_mdm_steward_decisions PRIMARY KEY (record_key),
        CONSTRAINT CK_mdm_steward_decisions_decision
            CHECK (decision IN ('MERGE', 'NEW', 'REJECT')),
        CONSTRAINT CK_mdm_steward_decisions_merge_target
            CHECK (decision <> 'MERGE' OR
                (golden_advisor_id IS NOT NULL AND LEN(LTRIM(RTRIM(golden_advisor_id))) > 0))
    );
END;

-- One current decision per source record; the app inserts or updates by record_key.
-- MERGE must reference an existing golden ID, validated by the app.
-- NEW creates an advisor; REJECT excludes the source identity from matching.
-- Writes belong here; the lakehouse shortcut is for notebook reads only.
