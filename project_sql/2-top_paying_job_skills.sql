with top_paying_job as(
    SELECT 
        job_id,
        job_title,
        salary_year_avg,
        job_posted_date,
        name as company_name
    from job_postings_fact
    LEFT JOIN company_dim on job_postings_fact.company_id=company_dim.company_id
    where 
        job_title_short='Data Analyst' AND
        job_location='Anywhere' AND
        salary_year_avg is NOT NULL
    order by 
        salary_year_avg desc
    limit 10
)
SELECT 
    top_paying_job.*, 
    skills
from top_paying_job
INNER JOIN skills_job_dim on top_paying_job.job_id=skills_job_dim.job_id
INNER JOIN skills_dim on skills_job_dim.skill_id=skills_dim.skill_id
order by 
    salary_year_avg desc

/*

Here's the breakdown of the most demanded skills for data analysts in 2023, based on job postings:
    SQL is leading with a bold count of 8.
    Python follows closely with a bold count of 7.
    Tableau is also highly sought after, with a bold count of 6.
    Other skills like R, Snowflake, Pandas, and Excel show varying degrees of demand.
*/
