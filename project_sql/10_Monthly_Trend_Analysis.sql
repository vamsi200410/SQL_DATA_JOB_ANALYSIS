-- ============================================================
-- QUESTION 10: How have monthly job postings and average 
--              salaries trended over time, and what is the 
--              month-over-month growth for each job role?
-- ============================================================
-- Window Functions Covered:
--   LAG()              → Compare with previous month's value
--   LEAD()             → Peek at next month's value
--   SUM() OVER()       → Running/cumulative total of job count
--   AVG() OVER()       → Rolling 3-month moving average salary
--   COUNT() OVER()     → Running count of postings
--   MAX() OVER()       → Overall max salary in the partition
--   MIN() OVER()       → Overall min salary in the partition
-- ============================================================

WITH monthly_stats AS (
    SELECT
        job_title_short                                     AS job_role,
        DATE_TRUNC('month', job_posted_date)::DATE          AS posting_month,
        COUNT(job_id)                                       AS monthly_postings,
        ROUND(AVG(salary_year_avg), 0)                      AS avg_monthly_salary
    FROM job_postings_fact
    WHERE
        job_title_short IN ('Data Analyst', 'Data Scientist', 'Data Engineer')
        AND salary_year_avg IS NOT NULL
    GROUP BY
        job_title_short,
        DATE_TRUNC('month', job_posted_date)::DATE
)

SELECT
    job_role,
    posting_month,
    monthly_postings,
    avg_monthly_salary,

    -- Previous month's posting count (MoM comparison)
    LAG(monthly_postings, 1) OVER (
        PARTITION BY job_role
        ORDER BY posting_month
    )                                                       AS prev_month_postings,

    -- Next month's posting count (forward-looking)
    LEAD(monthly_postings, 1) OVER (
        PARTITION BY job_role
        ORDER BY posting_month
    )                                                       AS next_month_postings,

    -- Month-over-Month change in postings
    monthly_postings - LAG(monthly_postings, 1) OVER (
        PARTITION BY job_role
        ORDER BY posting_month
    )                                                       AS mom_posting_change,

    -- Cumulative (running) total of job postings
    SUM(monthly_postings) OVER (
        PARTITION BY job_role
        ORDER BY posting_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                       AS cumulative_postings,

    -- Running count of months tracked per role
    COUNT(posting_month) OVER (
        PARTITION BY job_role
        ORDER BY posting_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                       AS months_tracked,

    -- 3-Month Rolling Average Salary (smoothed trend)
    ROUND(
        AVG(avg_monthly_salary) OVER (
            PARTITION BY job_role
            ORDER BY posting_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 0
    )                                                       AS rolling_3m_avg_salary,

    -- Highest salary month ever seen for this role (up to now)
    MAX(avg_monthly_salary) OVER (
        PARTITION BY job_role
        ORDER BY posting_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                       AS running_max_salary,

    -- Lowest salary month ever seen for this role (up to now)
    MIN(avg_monthly_salary) OVER (
        PARTITION BY job_role
        ORDER BY posting_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )                                                       AS running_min_salary

FROM monthly_stats
ORDER BY
    job_role,
    posting_month;
