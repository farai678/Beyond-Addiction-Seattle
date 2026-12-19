

-- DIMENSION TABLES

CREATE TABLE IF NOT EXISTS dim_geography (
    geography_id TEXT PRIMARY KEY,
    geography_name TEXT NOT NULL UNIQUE,
    geography_level TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS dim_dataset (
    source_table TEXT PRIMARY KEY,
    research_domain TEXT NOT NULL,
    source_archive TEXT NOT NULL,
    source_file TEXT NOT NULL,
    source_row_count INTEGER NOT NULL
        CHECK (source_row_count >= 0)
);

CREATE TABLE IF NOT EXISTS dim_youth_indicator (
    indicator_id INTEGER PRIMARY KEY,
    indicator_name TEXT NOT NULL,
    research_category TEXT NOT NULL,
    UNIQUE (indicator_name, research_category)
);

CREATE TABLE IF NOT EXISTS dim_discharge_outcome (
    reason_code INTEGER PRIMARY KEY,
    discharge_outcome TEXT NOT NULL UNIQUE
);

-- FACT TABLE: YOUTH SURVEY

CREATE TABLE IF NOT EXISTS fact_youth_indicator (
    survey_year INTEGER NOT NULL,
    grade INTEGER NOT NULL CHECK (grade IN (6, 8, 10)),
    indicator_id INTEGER NOT NULL,
    geography_id TEXT NOT NULL,
    variable_id TEXT,
    question_text TEXT,
    response_text TEXT,
    respondent_total REAL,
    response_count REAL,
    response_percent REAL
        CHECK (response_percent BETWEEN 0 AND 100),
    confidence_interval_pp REAL,
    unavailable INTEGER NOT NULL
        CHECK (unavailable IN (0, 1)),
    source_table TEXT NOT NULL,

    PRIMARY KEY (
        survey_year, grade, indicator_id, geography_id
    ),

    FOREIGN KEY (indicator_id)
        REFERENCES dim_youth_indicator(indicator_id),

    FOREIGN KEY (geography_id)
        REFERENCES dim_geography(geography_id),

    FOREIGN KEY (source_table)
        REFERENCES dim_dataset(source_table)
);

-- FACT TABLE: OVERDOSE MORTALITY

CREATE TABLE IF NOT EXISTS fact_overdose_mortality (
    reporting_year INTEGER NOT NULL,
    geography_id TEXT NOT NULL,
    time_aggregation TEXT NOT NULL,
    drug_category TEXT NOT NULL,
    death_count REAL CHECK (death_count >= 0),
    population REAL CHECK (population >= 0),
    crude_death_rate REAL CHECK (crude_death_rate >= 0),
    adjusted_death_rate REAL CHECK (adjusted_death_rate >= 0),
    adjusted_lower_ci REAL,
    adjusted_upper_ci REAL,
    suppressed INTEGER NOT NULL
        CHECK (suppressed IN (0, 1)),
    source_table TEXT NOT NULL,

    PRIMARY KEY (
        reporting_year, geography_id,
        time_aggregation, drug_category
    ),

    FOREIGN KEY (geography_id)
        REFERENCES dim_geography(geography_id),

    FOREIGN KEY (source_table)
        REFERENCES dim_dataset(source_table)
);

-- FACT TABLE: HOMELESSNESS POPULATION

CREATE TABLE IF NOT EXISTS fact_homelessness_population (
    reporting_year INTEGER NOT NULL,
    geography_id TEXT NOT NULL,
    sheltered INTEGER NOT NULL CHECK (sheltered >= 0),
    unsheltered INTEGER NOT NULL CHECK (unsheltered >= 0),
    total_homelessness INTEGER NOT NULL,
    unsheltered_percent REAL
        CHECK (unsheltered_percent BETWEEN 0 AND 100),
    source_table TEXT NOT NULL,

    CHECK (total_homelessness = sheltered + unsheltered),

    PRIMARY KEY (reporting_year, geography_id),

    FOREIGN KEY (geography_id)
        REFERENCES dim_geography(geography_id),

    FOREIGN KEY (source_table)
        REFERENCES dim_dataset(source_table)
);

-- FACT TABLE: HOMELESSNESS VULNERABILITIES

CREATE TABLE IF NOT EXISTS fact_homelessness_vulnerability (
    reporting_year INTEGER NOT NULL,
    geography_id TEXT NOT NULL,
    vulnerability TEXT NOT NULL,
    overall_percent REAL
        CHECK (overall_percent BETWEEN 0 AND 100),
    sheltered_percent REAL
        CHECK (sheltered_percent BETWEEN 0 AND 100),
    unsheltered_percent REAL
        CHECK (unsheltered_percent BETWEEN 0 AND 100),
    difference_pp REAL,
    source_table TEXT NOT NULL,

    PRIMARY KEY (
        reporting_year, geography_id, vulnerability
    ),

    FOREIGN KEY (geography_id)
        REFERENCES dim_geography(geography_id),

    FOREIGN KEY (source_table)
        REFERENCES dim_dataset(source_table)
);

-- FACT TABLE: TREATMENT OUTCOMES

CREATE TABLE IF NOT EXISTS fact_treatment_outcome (
    reporting_year INTEGER NOT NULL,
    geography_id TEXT NOT NULL,
    reason_code INTEGER NOT NULL,
    discharge_count INTEGER NOT NULL
        CHECK (discharge_count >= 0),
    discharge_percent REAL
        CHECK (discharge_percent BETWEEN 0 AND 100),
    source_table TEXT NOT NULL,

    PRIMARY KEY (
        reporting_year, geography_id, reason_code
    ),

    FOREIGN KEY (reason_code)
        REFERENCES dim_discharge_outcome(reason_code),

    FOREIGN KEY (geography_id)
        REFERENCES dim_geography(geography_id),

    FOREIGN KEY (source_table)
        REFERENCES dim_dataset(source_table)
);

-- FACT TABLE: TREATMENT OUTCOMES BY AGE

CREATE TABLE IF NOT EXISTS fact_treatment_age_outcome (
    reporting_year INTEGER NOT NULL,
    geography_id TEXT NOT NULL,
    age_group TEXT NOT NULL,
    outcome_group TEXT NOT NULL,
    discharge_count INTEGER NOT NULL
        CHECK (discharge_count >= 0),
    discharge_percent REAL
        CHECK (discharge_percent BETWEEN 0 AND 100),
    count_source_table TEXT NOT NULL,
    percent_source_table TEXT NOT NULL,

    PRIMARY KEY (
        reporting_year, geography_id,
        age_group, outcome_group
    ),

    FOREIGN KEY (geography_id)
        REFERENCES dim_geography(geography_id),

    FOREIGN KEY (count_source_table)
        REFERENCES dim_dataset(source_table),

    FOREIGN KEY (percent_source_table)
        REFERENCES dim_dataset(source_table)
);

-- FACT TABLE: SOCIAL REINTEGRATION

CREATE TABLE IF NOT EXISTS fact_social_reintegration (
    reporting_year INTEGER NOT NULL,
    geography_id TEXT NOT NULL,
    indicator TEXT NOT NULL,
    paired_records INTEGER NOT NULL
        CHECK (paired_records > 0),
    admission_count INTEGER NOT NULL,
    discharge_count INTEGER NOT NULL,
    admission_percent REAL
        CHECK (admission_percent BETWEEN 0 AND 100),
    discharge_percent REAL
        CHECK (discharge_percent BETWEEN 0 AND 100),
    change_pp REAL,
    source_table TEXT NOT NULL,

    CHECK (admission_count BETWEEN 0 AND paired_records),
    CHECK (discharge_count BETWEEN 0 AND paired_records),

    PRIMARY KEY (
        reporting_year, geography_id, indicator
    ),

    FOREIGN KEY (geography_id)
        REFERENCES dim_geography(geography_id),

    FOREIGN KEY (source_table)
        REFERENCES dim_dataset(source_table)
);

-- PARTICIPANT-LED INTERVENTION TABLE

CREATE TABLE IF NOT EXISTS program_intervention (
    program_id INTEGER PRIMARY KEY,
    program_name TEXT NOT NULL UNIQUE,
    research_rationale TEXT NOT NULL,
    participant_leadership TEXT NOT NULL,
    proposed_service TEXT NOT NULL,
    evidence_or_model_inspiration TEXT,
    status TEXT NOT NULL,
    source_table TEXT NOT NULL,

    FOREIGN KEY (source_table)
        REFERENCES dim_dataset(source_table)
);

