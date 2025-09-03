--QUESTION : Compare Data Analyst vs Data Scientist salaries and skill demand side-by-side per company

-- This query shows:
-- Company name
-- Average salary for Data Analyst
-- Average salary for Data Scientist
-- Number of skills required for each role

WITH salary_skills AS (
  SELECT
    company_dim.name AS company_name,
    ROUND(AVG(CASE WHEN job_postings_fact.job_title_short = 'Data Analyst'
                   THEN job_postings_fact.salary_year_avg END), 2) AS avg_salary_data_analyst,
    ROUND(AVG(CASE WHEN job_postings_fact.job_title_short = 'Data Scientist'
                   THEN job_postings_fact.salary_year_avg END), 2) AS avg_salary_data_scientist,
    COUNT(DISTINCT CASE WHEN job_postings_fact.job_title_short = 'Data Analyst'
                           THEN skills_job_dim.skill_id END) AS skills_required_data_analyst,
    COUNT(DISTINCT CASE WHEN job_postings_fact.job_title_short = 'Data Scientist'
                           THEN skills_job_dim.skill_id END) AS skills_required_data_scientist
  FROM job_postings_fact
  JOIN company_dim ON job_postings_fact.company_id = company_dim.company_id
  LEFT JOIN skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
  WHERE job_postings_fact.job_title_short IN ('Data Analyst', 'Data Scientist')
    AND job_postings_fact.salary_year_avg IS NOT NULL
  GROUP BY company_dim.name
)
SELECT *
FROM salary_skills
WHERE avg_salary_data_analyst IS NOT NULL OR avg_salary_data_scientist IS NOT NULL
ORDER BY
  COALESCE(avg_salary_data_scientist, avg_salary_data_analyst) DESC;


    