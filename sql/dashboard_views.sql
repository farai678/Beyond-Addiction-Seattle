BEGIN TRANSACTION;

DROP VIEW IF EXISTS "vw_youth_regional_comparison";

CREATE VIEW "vw_youth_regional_comparison" AS
SELECT
    kc.survey_year,
    kc.grade,
    d.research_category,
    d.indicator_name,

    ROUND(kc.response_percent, 2) AS king_county_percent,

    ROUND(wa.response_percent, 2) AS washington_percent,

    ROUND(
        kc.response_percent - wa.response_percent, 2
    ) AS difference_pp,

    s.significant_difference_flag AS source_significance_flag

FROM fact_youth_indicator AS kc

INNER JOIN fact_youth_indicator AS wa
    ON kc.survey_year = wa.survey_year
    AND kc.grade = wa.grade
    AND kc.indicator_id = wa.indicator_id

INNER JOIN dim_youth_indicator AS d
    ON kc.indicator_id = d.indicator_id

INNER JOIN stg_hys_hys_key_indicators AS s
    ON kc.survey_year = s.survey_year
    AND kc.grade = s.grade
    AND d.indicator_name = s.indicator
    AND d.research_category = s.research_category

WHERE kc.geography_id = 'KC'
    AND wa.geography_id = 'WA'
    AND kc.unavailable = 0
    AND wa.unavailable = 0

ORDER BY ABS(
    kc.response_percent - wa.response_percent
) DESC;

DROP VIEW IF EXISTS "vw_youth_grade_comparison";

CREATE VIEW "vw_youth_grade_comparison" AS
SELECT
    d.research_category,
    d.indicator_name,

    ROUND(MAX(CASE
        WHEN f.grade = 6 THEN f.response_percent
    END), 2) AS grade_6_percent,

    ROUND(MAX(CASE
        WHEN f.grade = 8 THEN f.response_percent
    END), 2) AS grade_8_percent,

    ROUND(MAX(CASE
        WHEN f.grade = 10 THEN f.response_percent
    END), 2) AS grade_10_percent

FROM fact_youth_indicator AS f

INNER JOIN dim_youth_indicator AS d
    ON f.indicator_id = d.indicator_id

WHERE f.geography_id = 'KC'
    AND f.unavailable = 0

GROUP BY
    d.research_category,
    d.indicator_name

ORDER BY
    d.research_category,
    d.indicator_name;

DROP VIEW IF EXISTS "vw_overdose_mortality_trends";

CREATE VIEW "vw_overdose_mortality_trends" AS
WITH annual_trends AS (

    SELECT
        f.reporting_year,
        g.geography_name,
        f.death_count,
        f.adjusted_death_rate,

        LAG(f.death_count) OVER (
            PARTITION BY
                f.geography_id,
                f.drug_category,
                f.time_aggregation
            ORDER BY f.reporting_year
        ) AS previous_year_deaths

    FROM fact_overdose_mortality AS f

    INNER JOIN dim_geography AS g
        ON f.geography_id = g.geography_id

    WHERE f.suppressed = 0
)

SELECT
    reporting_year,
    geography_name,
    death_count,
    adjusted_death_rate,
    previous_year_deaths,

    ROUND(
        100.0 * (death_count - previous_year_deaths)
        / NULLIF(previous_year_deaths, 0),
        2
    ) AS percent_change

FROM annual_trends

ORDER BY geography_name, reporting_year;

DROP VIEW IF EXISTS "vw_regional_mortality_rate_comparison";

CREATE VIEW "vw_regional_mortality_rate_comparison" AS
SELECT
    kc.reporting_year,

    kc.adjusted_death_rate AS king_county_rate,

    wa.adjusted_death_rate AS washington_rate,

    ROUND(
        kc.adjusted_death_rate - wa.adjusted_death_rate,
        2
    ) AS rate_difference_per_100k

FROM fact_overdose_mortality AS kc

INNER JOIN fact_overdose_mortality AS wa

    ON kc.reporting_year = wa.reporting_year
    AND kc.drug_category = wa.drug_category
    AND kc.time_aggregation = wa.time_aggregation

WHERE kc.geography_id = 'KC'
    AND wa.geography_id = 'WA'
    AND kc.suppressed = 0
    AND wa.suppressed = 0

ORDER BY kc.reporting_year;

DROP VIEW IF EXISTS "vw_homelessness_population_trends";

CREATE VIEW "vw_homelessness_population_trends" AS
WITH housing_trends AS (

    SELECT
        reporting_year,
        sheltered,
        unsheltered,
        total_homelessness,
        unsheltered_percent,

        LAG(total_homelessness) OVER (
            PARTITION BY geography_id
            ORDER BY reporting_year
        ) AS previous_observation_total

    FROM fact_homelessness_population

    WHERE geography_id = 'KC'
)

SELECT
    reporting_year,
    sheltered,
    unsheltered,
    total_homelessness,
    ROUND(unsheltered_percent, 2) AS unsheltered_percent,

    ROUND(
        100.0 * (
            total_homelessness - previous_observation_total
        ) / NULLIF(previous_observation_total, 0),
        2
    ) AS change_since_previous_observation_pct

FROM housing_trends

ORDER BY reporting_year;

DROP VIEW IF EXISTS "vw_homelessness_vulnerability_comparison";

CREATE VIEW "vw_homelessness_vulnerability_comparison" AS
SELECT
    f.reporting_year,
    g.geography_name,
    f.vulnerability,
    f.overall_percent,
    f.sheltered_percent,
    f.unsheltered_percent,
    f.difference_pp

FROM fact_homelessness_vulnerability AS f

INNER JOIN dim_geography AS g
    ON f.geography_id = g.geography_id

ORDER BY f.difference_pp DESC, f.vulnerability;

DROP VIEW IF EXISTS "vw_treatment_discharge_outcomes";

CREATE VIEW "vw_treatment_discharge_outcomes" AS
SELECT
    wa.reporting_year,
    d.discharge_outcome,

    wa.discharge_count AS washington_count,

    other.discharge_count AS other_jurisdictions_count,

    wa.discharge_percent AS washington_percent,

    other.discharge_percent AS other_jurisdictions_percent,

    ROUND(
        wa.discharge_percent - other.discharge_percent,
        2
    ) AS difference_pp

FROM fact_treatment_outcome AS wa

INNER JOIN fact_treatment_outcome AS other
    ON wa.reporting_year = other.reporting_year
    AND wa.reason_code = other.reason_code

INNER JOIN dim_discharge_outcome AS d
    ON wa.reason_code = d.reason_code

WHERE wa.geography_id = 'WA'
    AND other.geography_id = 'OTHER'

ORDER BY wa.reason_code;

DROP VIEW IF EXISTS "vw_youth_treatment_outcomes";

CREATE VIEW "vw_youth_treatment_outcomes" AS
SELECT
    reporting_year,
    age_group,
    outcome_group,
    discharge_count,
    discharge_percent

FROM fact_treatment_age_outcome

WHERE geography_id = 'WA'

AND age_group IN (
    'Adolescents (12-17)',
    'Young adults (18-24)'
)

ORDER BY age_group, outcome_group;

DROP VIEW IF EXISTS "vw_social_reintegration";

CREATE VIEW "vw_social_reintegration" AS
SELECT
    reporting_year,
    indicator,
    paired_records,
    admission_count,
    discharge_count,
    admission_percent,
    discharge_percent,

    ROUND(
        100.0 * (discharge_count - admission_count)
        / NULLIF(paired_records, 0),
        2
    ) AS calculated_change_pp

FROM fact_social_reintegration

WHERE geography_id = 'WA'

ORDER BY indicator;

DROP VIEW IF EXISTS "vw_participant_led_programs";

CREATE VIEW "vw_participant_led_programs" AS
SELECT
    program_name,
    research_rationale,
    participant_leadership,
    proposed_service,
    status

FROM program_intervention

ORDER BY program_id;

DROP VIEW IF EXISTS "vw_dashboard_youth_indicators";

CREATE VIEW "vw_dashboard_youth_indicators" AS
SELECT
    f.survey_year,
    f.grade,
    g.geography_name,
    d.research_category,
    d.indicator_name,
    f.variable_id,
    f.question_text,
    f.response_text,
    f.respondent_total,
    f.response_percent,
    f.confidence_interval_pp,
    f.unavailable,
    f.source_table

FROM fact_youth_indicator AS f

INNER JOIN dim_geography AS g
    ON f.geography_id = g.geography_id

INNER JOIN dim_youth_indicator AS d
    ON f.indicator_id = d.indicator_id;

DROP VIEW IF EXISTS "vw_dashboard_substance_mortality";

CREATE VIEW "vw_dashboard_substance_mortality" AS
SELECT
    reporting_year,
    location,
    time_aggregation,
    drug_category,
    death_count,
    crude_death_rate,
    adjusted_death_rate,
    death_count_suppressed

FROM stg_overdose_substance_mortality_trends;

DROP VIEW IF EXISTS "vw_dashboard_treatment_age_groups";

CREATE VIEW "vw_dashboard_treatment_age_groups" AS
SELECT
    f.reporting_year,
    g.geography_name,
    f.age_group,
    f.outcome_group,
    f.discharge_count,
    f.discharge_percent

FROM fact_treatment_age_outcome AS f

INNER JOIN dim_geography AS g
    ON f.geography_id = g.geography_id;

DROP VIEW IF EXISTS "vw_dashboard_community_connection";

CREATE VIEW "vw_dashboard_community_connection" AS
SELECT
    indicator,
    eligible_records,
    paired_records,
    admission_count,
    discharge_count,
    coverage_percent,
    admission_percent,
    discharge_percent,
    change_pp

FROM stg_recovery_self_help_attendance_summary;

DROP VIEW IF EXISTS "vw_dashboard_participant_governance";

CREATE VIEW "vw_dashboard_participant_governance" AS
SELECT
    governance_component,
    proposed_action,
    purpose

FROM stg_recovery_lived_experience_governance_framework;

DROP VIEW IF EXISTS "vw_dashboard_program_evaluation";

CREATE VIEW "vw_dashboard_program_evaluation" AS
SELECT
    evaluation_domain,
    proposed_indicator,
    eligible_population_or_denominator,
    proposed_measurement_period,
    measurement_source,
    status

FROM stg_recovery_participant_led_monitoring_evaluation_plan;

COMMIT;
