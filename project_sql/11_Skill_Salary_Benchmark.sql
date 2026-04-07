-- ============================================================
-- QUESTION 11: For each skill, what is the salary benchmark 
--              (best, worst, nearest competitor), and how does 
--              each company's pay compare to the top payer 
--              within that skill group?
-- ============================================================
-- Window Functions Covered:
--   FIRST_VALUE()      → Highest paying company for each skill
--   LAST_VALUE()       → Lowest paying company for each skill
--   NTH_VALUE(n)       → 2nd and 3rd best paying company per skill
--   SUM() OVER()       → Total salary pool per skill
--   AVG() OVER()       → Average salary across all companies per skill
--   COUNT() OVER()     → Number of companies offering that skill
--   salary_gap         → Derived: difference from top payer (FIRST_VALUE)
-- ============================================================

WITH skill_company_salary AS (
    SELECT
        skills_dim.skills                       AS skill_name,
        skills_dim.type                         AS skill_type,
        company_dim.name                        AS company_name,
        ROUND(AVG(job_postings_fact.salary_year_avg), 0) AS avg_salary,
        COUNT(DISTINCT job_postings_fact.job_id) AS job_count
    FROM job_postings_fact
    JOIN skills_job_dim
        ON job_postings_fact.job_id  = skills_job_dim.job_id
    JOIN skills_dim
        ON skills_job_dim.skill_id   = skills_dim.skill_id
    JOIN company_dim
        ON job_postings_fact.company_id = company_dim.company_id
    WHERE
        job_postings_fact.job_title_short = 'Data Analyst'
        AND job_postings_fact.salary_year_avg IS NOT NULL
    GROUP BY
        skills_dim.skills,
        skills_dim.type,
        company_dim.name
    HAVING COUNT(DISTINCT job_postings_fact.job_id) >= 2  -- at least 2 jobs
)

SELECT
    skill_name,
    skill_type,
    company_name,
    avg_salary,
    job_count,

    -- Best paying company for this skill (row with highest avg_salary)
    FIRST_VALUE(company_name) OVER (
        PARTITION BY skill_name
        ORDER BY avg_salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                                       AS top_paying_company,

    -- Lowest paying company for this skill
    LAST_VALUE(company_name) OVER (
        PARTITION BY skill_name
        ORDER BY avg_salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                                       AS lowest_paying_company,

    -- 2nd best paying company for this skill
    NTH_VALUE(company_name, 2) OVER (
        PARTITION BY skill_name
        ORDER BY avg_salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                                       AS second_best_company,

    -- 3rd best paying company for this skill
    NTH_VALUE(company_name, 3) OVER (
        PARTITION BY skill_name
        ORDER BY avg_salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    )                                                       AS third_best_company,

    -- How much this company pays LESS than the top payer for this skill
    FIRST_VALUE(avg_salary) OVER (
        PARTITION BY skill_name
        ORDER BY avg_salary DESC
        ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
    ) - avg_salary                                          AS gap_from_top_payer,

    -- Market average salary for this skill across all companies
    ROUND(
        AVG(avg_salary) OVER (
            PARTITION BY skill_name
        ), 0
    )                                                       AS market_avg_salary,

    -- Total salary pool for this skill (sum of all company averages)
    SUM(avg_salary) OVER (
        PARTITION BY skill_name
    )                                                       AS skill_salary_pool,

    -- How many companies are hiring for this skill
    COUNT(company_name) OVER (
        PARTITION BY skill_name
    )                                                       AS companies_hiring

FROM skill_company_salary
ORDER BY
    skill_name,
    avg_salary DESC;
