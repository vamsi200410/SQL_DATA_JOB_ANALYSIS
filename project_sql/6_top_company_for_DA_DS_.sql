-- QUESTION : Which company are offering the highest average salaries for Data Analyst and Data Scientist
--Identify the top company for Data Analyst and Data Scientist roles 

SELECT 
    company_dim.name AS company_name,
    job_postings_fact.job_title_short,
    ROUND(AVG(job_postings_fact.salary_year_avg), 2) AS avg_salary
FROM job_postings_fact
JOIN company_dim 
    ON job_postings_fact.company_id = company_dim.company_id
WHERE job_postings_fact.job_title_short IN ('Data Analyst', 'Data Scientist')
  AND job_postings_fact.salary_year_avg IS NOT NULL
GROUP BY 
company_dim.name, job_postings_fact.job_title_short
ORDER BY 
avg_salary DESC
Limit 2;
