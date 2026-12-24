/* ⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️⚠️
Database Load Issues (follow if receiving permission denied when running SQL code below)

NOTE: If you are having issues with permissions. And you get error: 

'could not open file "[your file path]\job_postings_fact.csv" for reading: Permission denied.'

1. Open pgAdmin
2. In Object Explorer (left-hand pane), navigate to `sql_course` database
3. Right-click `sql_course` and select `PSQL Tool`
    - This opens a terminal window to write the following code
4. Get the absolute file path of your csv files
    1. Find path by right-clicking a CSV file in VS Code and selecting “Copy Path”
5. Paste the following into `PSQL Tool`, (with the CORRECT file path)

\copy company_dim FROM '[Insert File Path]/company_dim.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\copy skills_dim FROM '[Insert File Path]/skills_dim.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\copy job_postings_fact FROM '[Insert File Path]/job_postings_fact.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\copy skills_job_dim FROM '[Insert File Path]/skills_job_dim.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

*/

-- NOTE: This has been updated from the video to fix issues with encoding
/*
\COPY company_dim
FROM 'C:\Users\DELL\Desktop\sql_project_data_job_analysis\csv_files\company_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\COPY skills_dim
FROM 'C:\Users\DELL\Desktop\sql_project_data_job_analysis\csv_files\skills_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\COPY job_postings_fact
FROM 'C:\Users\DELL\Desktop\sql_project_data_job_analysis\csv_files\job_postings_fact.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');

\COPY skills_job_dim
FROM 'C:\Users\DELL\Desktop\sql_project_data_job_analysis\csv_files\skills_job_dim.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
*/
WITH company_job_count AS (
SELECT company_id,
job_title_short,
  COUNT(*) as total_jobs
FROM job_postings_fact
GROUP BY company_id
 )
 SELECT company_dim.name,
    company_job_count.total_jobs
  FROM company_dim
 LEFT JOIN company_job_count ON company_job_count.company_id=company_dim.company_id
ORDER BY total_jobs DESC
--------
with remote_job_skills as(
select 
  skill_id ,
  COUNT(*) AS skill_count
from skills_job_dim as skills_to_job
inner join job_postings_fact as job_postings on  job_postings.job_id=skills_to_job.job_id
where job_postings.job_work_from_home= true
GROUP by skill_id
)
select
   skills.skill_id,
   skills as skill_name,
   skill_count 
 from remote_job_skills
inner join skills_dim as skills on skills.skill_id=remote_job_skills.skill_id
ORDER by skill_count desc
limit 5;
-------
select 
 job_title_short,
 company_id,
 job_location
 from january_jobs
UNION all
select 
 job_title_short,
 company_id,
 job_location
 from february_jobs
UNION all
select 
 job_title_short,
 company_id,
 job_location
 from march_jobs
----------
-- can remove table name  quarter1_job_postings the best solving 
select 
  quarter1_job_postings.job_title_short,
  quarter1_job_postings.job_location,
  quarter1_job_postings.job_via,
  quarter1_job_postings.job_posted_date::date,
   quarter1_job_postings.salary_year_avg
 from (
select * from january_jobs
UNION all
select * from february_jobs
UNION all
select * from march_jobs
) as quarter1_job_postings
where 
quarter1_job_postings.salary_year_avg > 70000
and 
quarter1_job_postings.job_title_short='Data Analyst'

ORDER by quarter1_job_postings.salary_year_avg desc