PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;

DELETE FROM "fact_youth_indicator";

DELETE FROM "fact_overdose_mortality";

DELETE FROM "fact_homelessness_population";

DELETE FROM "fact_homelessness_vulnerability";

DELETE FROM "fact_treatment_outcome";

DELETE FROM "fact_treatment_age_outcome";

DELETE FROM "fact_social_reintegration";

DELETE FROM "program_intervention";


        INSERT INTO fact_youth_indicator (
            survey_year,
            grade,
            indicator_id,
            geography_id,
            variable_id,
            question_text,
            response_text,
            respondent_total,
            response_count,
            response_percent,
            confidence_interval_pp,
            unavailable,
            source_table
        )
        SELECT
            s.survey_year,
            s.grade,
            d.indicator_id,
            'KC',
            s.variable_id,
            s.question_text,
            s.response_text,
            s.king_county_total,
            s.king_county_count,
            s.king_county_percent,
            s.king_county_ci_pp,
            s.king_county_unavailable,
            'stg_hys_hys_key_indicators'

        FROM stg_hys_hys_key_indicators AS s

        INNER JOIN dim_youth_indicator AS d
            ON s.indicator = d.indicator_name
            AND s.research_category = d.research_category;
    


        INSERT INTO fact_youth_indicator (
            survey_year,
            grade,
            indicator_id,
            geography_id,
            variable_id,
            question_text,
            response_text,
            respondent_total,
            response_count,
            response_percent,
            confidence_interval_pp,
            unavailable,
            source_table
        )
        SELECT
            s.survey_year,
            s.grade,
            d.indicator_id,
            'WA',
            s.variable_id,
            s.question_text,
            s.response_text,
            s.state_total,
            s.state_count,
            s.state_percent,
            s.state_ci_pp,
            s.state_unavailable,
            'stg_hys_hys_key_indicators'

        FROM stg_hys_hys_key_indicators AS s

        INNER JOIN dim_youth_indicator AS d
            ON s.indicator = d.indicator_name
            AND s.research_category = d.research_category;
    


    INSERT INTO fact_overdose_mortality (
        reporting_year,
        geography_id,
        time_aggregation,
        drug_category,
        death_count,
        population,
        crude_death_rate,
        adjusted_death_rate,
        adjusted_lower_ci,
        adjusted_upper_ci,
        suppressed,
        source_table
    )

    SELECT
        reporting_year,

        CASE
            WHEN location = 'King County' THEN 'KC'
            WHEN location = 'Statewide' THEN 'WA'
        END,

        time_aggregation,
        drug_category,
        death_count,
        population,
        crude_death_rate,
        adjusted_death_rate,
        adjusted_lower_ci,
        adjusted_upper_ci,
        death_count_suppressed,
        'stg_overdose_overall_overdose_mortality_trends'

    FROM stg_overdose_overall_overdose_mortality_trends;



    INSERT INTO fact_homelessness_population (
        reporting_year,
        geography_id,
        sheltered,
        unsheltered,
        total_homelessness,
        unsheltered_percent,
        source_table
    )

    SELECT
        year,
        'KC',
        sheltered,
        unsheltered,
        total_homelessness,
        unsheltered_percent,
        'stg_overdose_king_county_homelessness_trends'

    FROM stg_overdose_king_county_homelessness_trends;



    INSERT INTO fact_homelessness_vulnerability (
        reporting_year,
        geography_id,
        vulnerability,
        overall_percent,
        sheltered_percent,
        unsheltered_percent,
        difference_pp,
        source_table
    )

    SELECT
        year,
        'KC',
        vulnerability,
        overall_percent,
        sheltered_percent,
        unsheltered_percent,
        difference_pp,
        'stg_overdose_homelessness_vulnerability_profile_2026'

    FROM stg_overdose_homelessness_vulnerability_profile_2026;



        INSERT INTO fact_treatment_outcome (
            reporting_year,
            geography_id,
            reason_code,
            discharge_count,
            discharge_percent,
            source_table
        )

        SELECT
            2023,
            'WA',
            reason_code,
            washington_count,
            washington_percent,
            'stg_recovery_treatment_discharge_outcome_comparison'

        FROM stg_recovery_treatment_discharge_outcome_comparison;
    


        INSERT INTO fact_treatment_outcome (
            reporting_year,
            geography_id,
            reason_code,
            discharge_count,
            discharge_percent,
            source_table
        )

        SELECT
            2023,
            'OTHER',
            reason_code,
            other_jurisdictions_count,
            other_jurisdictions_percent,
            'stg_recovery_treatment_discharge_outcome_comparison'

        FROM stg_recovery_treatment_discharge_outcome_comparison;
    


        INSERT INTO fact_treatment_age_outcome (
            reporting_year,
            geography_id,
            age_group,
            outcome_group,
            discharge_count,
            discharge_percent,
            count_source_table,
            percent_source_table
        )

        SELECT
            2023,
            'WA',
            c.age_research_group,
            'Completed',
            c."Completed",
            p."Completed",
            'stg_recovery_treatment_outcome_counts_by_age',
            'stg_recovery_treatment_outcome_percentages_by_age'

        FROM stg_recovery_treatment_outcome_counts_by_age AS c

        INNER JOIN
            stg_recovery_treatment_outcome_percentages_by_age AS p

        ON c.age_research_group = p.age_research_group;
    


        INSERT INTO fact_treatment_age_outcome (
            reporting_year,
            geography_id,
            age_group,
            outcome_group,
            discharge_count,
            discharge_percent,
            count_source_table,
            percent_source_table
        )

        SELECT
            2023,
            'WA',
            c.age_research_group,
            'Transferred',
            c."Transferred",
            p."Transferred",
            'stg_recovery_treatment_outcome_counts_by_age',
            'stg_recovery_treatment_outcome_percentages_by_age'

        FROM stg_recovery_treatment_outcome_counts_by_age AS c

        INNER JOIN
            stg_recovery_treatment_outcome_percentages_by_age AS p

        ON c.age_research_group = p.age_research_group;
    


        INSERT INTO fact_treatment_age_outcome (
            reporting_year,
            geography_id,
            age_group,
            outcome_group,
            discharge_count,
            discharge_percent,
            count_source_table,
            percent_source_table
        )

        SELECT
            2023,
            'WA',
            c.age_research_group,
            'Discontinued',
            c."Discontinued",
            p."Discontinued",
            'stg_recovery_treatment_outcome_counts_by_age',
            'stg_recovery_treatment_outcome_percentages_by_age'

        FROM stg_recovery_treatment_outcome_counts_by_age AS c

        INNER JOIN
            stg_recovery_treatment_outcome_percentages_by_age AS p

        ON c.age_research_group = p.age_research_group;
    


        INSERT INTO fact_treatment_age_outcome (
            reporting_year,
            geography_id,
            age_group,
            outcome_group,
            discharge_count,
            discharge_percent,
            count_source_table,
            percent_source_table
        )

        SELECT
            2023,
            'WA',
            c.age_research_group,
            'Other discharge outcomes',
            c."Other discharge outcomes",
            p."Other discharge outcomes",
            'stg_recovery_treatment_outcome_counts_by_age',
            'stg_recovery_treatment_outcome_percentages_by_age'

        FROM stg_recovery_treatment_outcome_counts_by_age AS c

        INNER JOIN
            stg_recovery_treatment_outcome_percentages_by_age AS p

        ON c.age_research_group = p.age_research_group;
    


    INSERT INTO fact_social_reintegration (
        reporting_year,
        geography_id,
        indicator,
        paired_records,
        admission_count,
        discharge_count,
        admission_percent,
        discharge_percent,
        change_pp,
        source_table
    )

    SELECT
        2023,
        'WA',
        indicator,
        paired_records,
        admission_count,
        discharge_count,
        admission_percent,
        discharge_percent,
        change_pp,
        'stg_recovery_social_reintegration_indicators'

    FROM stg_recovery_social_reintegration_indicators;



    INSERT INTO program_intervention (
        program_name,
        research_rationale,
        participant_leadership,
        proposed_service,
        evidence_or_model_inspiration,
        status,
        source_table
    )

    SELECT
        program,
        research_rationale,
        participant_leadership,
        proposed_service,
        evidence_or_model_inspiration,
        status,
        'stg_recovery_participant_led_intervention_strategy'

    FROM stg_recovery_participant_led_intervention_strategy;


COMMIT;
