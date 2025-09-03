
--Skill Salary Trend Over Time with Window Functions Objective:


--POSTGRES VERSION
WITH SkillSalaryByDate AS (
    SELECT 
        job_postings_fact.job_posted_date,
        skills_dim.skills,
        AVG(job_postings_fact.salary_year_avg) AS avg_salary
    FROM 
        job_postings_fact
    JOIN 
        skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    JOIN 
        skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE 
        job_postings_fact.salary_year_avg IS NOT NULL
        AND job_postings_fact.job_posted_date IS NOT NULL
    GROUP BY 
        job_postings_fact.job_posted_date,
        skills_dim.skills
),
RankedSkillTrends AS (
    SELECT 
        job_posted_date,
        skills,
        avg_salary,
        ROW_NUMBER() OVER (PARTITION BY job_posted_date ORDER BY avg_salary DESC) AS rank
    FROM 
        SkillSalaryByDate
)
SELECT 
    job_posted_date,
    skills,
    avg_salary
FROM 
    RankedSkillTrends
WHERE 
    rank <= 5
ORDER BY 
    job_posted_date ASC,
    avg_salary DESC;


-- MYSQL VERSION
WITH SkillSalaryByDate AS (
    SELECT 
        job_postings_fact.job_posted_date,
        skills_dim.skills,
        AVG(job_postings_fact.salary_year_avg) AS avg_salary
    FROM 
        job_postings_fact
    JOIN 
        skills_job_dim ON job_postings_fact.job_id = skills_job_dim.job_id
    JOIN 
        skills_dim ON skills_job_dim.skill_id = skills_dim.skill_id
    WHERE 
        job_postings_fact.salary_year_avg IS NOT NULL
        AND job_postings_fact.job_posted_date IS NOT NULL
    GROUP BY 
        job_postings_fact.job_posted_date,
        skills_dim.skills
),
RankedSkillTrends AS (
    SELECT 
        job_posted_date,
        skills,
        avg_salary,
        ROW_NUMBER() OVER (PARTITION BY job_posted_date ORDER BY avg_salary DESC) AS `rank`
    FROM 
        SkillSalaryByDate
)
SELECT 
    job_posted_date,
    skills,
    avg_salary
FROM 
    RankedSkillTrends
WHERE 
    `rank` <= 5
ORDER BY 
    job_posted_date ASC,
    avg_salary DESC;









