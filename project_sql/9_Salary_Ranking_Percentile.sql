-- ============================================================
-- QUESTION 9: How do Data Analyst salaries rank within each 
--             job category, and what salary tier/percentile 
--             does each job fall into?
-- ============================================================
-- Window Functions Covered:
--   ROW_NUMBER()   → Unique sequential rank (no ties)
--   RANK()         → Rank with gaps on ties
--   DENSE_RANK()   → Rank without gaps on ties
--   NTILE(4)       → Divide into salary quartiles (Q1–Q4)
--   PERCENT_RANK() → Relative position (0 to 1) within group
--   CUME_DIST()    → Cumulative distribution (% of rows <= current)
-- ============================================================

SELECT
    job_title,
    company_dim.name                           AS company_name,
    job_location,
    salary_year_avg,

    -- Unique rank per job role category (no ties allowed)
    ROW_NUMBER() OVER (
        PARTITION BY job_title_short
        ORDER BY salary_year_avg DESC
    )                                          AS row_num,

    -- Rank with gaps when salaries are tied
    RANK() OVER (
        PARTITION BY job_title_short
        ORDER BY salary_year_avg DESC
    )                                          AS salary_rank,

    -- Rank without gaps on ties (continuous ranking)
    DENSE_RANK() OVER (
        PARTITION BY job_title_short
        ORDER BY salary_year_avg DESC
    )                                          AS salary_dense_rank,

    -- Salary quartile bucket: Q1 (top 25%) → Q4 (bottom 25%)
    NTILE(4) OVER (
        PARTITION BY job_title_short
        ORDER BY salary_year_avg DESC
    )                                          AS salary_quartile,

    -- Percentile position (0.0 = lowest, 1.0 = highest)
    ROUND(
        CAST(PERCENT_RANK() OVER (
            PARTITION BY job_title_short
            ORDER BY salary_year_avg
        ) AS NUMERIC), 4
    )                                          AS percent_rank,

    -- What % of jobs in the same role earn <= this salary
    ROUND(
        CAST(CUME_DIST() OVER (
            PARTITION BY job_title_short
            ORDER BY salary_year_avg
        ) AS NUMERIC), 4
    )                                          AS cumulative_distribution

FROM job_postings_fact
LEFT JOIN company_dim
    ON job_postings_fact.company_id = company_dim.company_id
WHERE
    job_title_short IN ('Data Analyst', 'Data Scientist', 'Data Engineer')
    AND salary_year_avg IS NOT NULL
    AND job_work_from_home = TRUE

ORDER BY
    job_title_short,
    salary_rank;
