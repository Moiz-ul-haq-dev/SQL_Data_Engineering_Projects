-- DW - Load data from csv files into tables
DELETE FROM skills_job_dim;
DELETE FROM job_postings_fact;
DELETE FROM skills_dim;
DELETE FROM company_dim;

SELECT '========= loading company_dim table ========' as info;

INSERT INTO company_dim (company_id,name)
SELECT company_id,name
FROM read_csv(
  '../Data/company_dim.csv',
  header = true,
  delim = ',',
  quote = '"',
  escape = '"',
  strict_mode = false,
  null_padding = true
);

SELECT '========= loading skills_dim table ========' as info;

INSERT INTO skills_dim(skill_id,skill,type)
SELECT skill_id,skills,type
FROM read_csv(
   '../Data/skills_dim.csv',
  header = true,
  delim = ',',
  quote = '"',
  escape = '"',
  strict_mode = false,
  null_padding = true
);

SELECT '========= loading job_postings_fact table ========' as info;

INSERT INTO job_postings_fact(
    job_id,
    company_id,
    job_title_short,
    job_title,
    job_location,
    job_via,
    job_schedule_type,
    job_work_from_home,
    search_location,
    job_posted_date,
    job_no_degree_mention,
    job_health_insurance,
    job_country,
    salary_rate,
    salary_year_avg,
    salary_hour_avg
)
SELECT 
    job_id,
    company_id,
    job_title_short,
    job_title,
    job_location,
    job_via,
    job_schedule_type,
    job_work_from_home,
    search_location,
    job_posted_date,
    job_no_degree_mention,
    job_health_insurance,
    job_country,
    salary_rate,
    salary_year_avg,
    salary_hour_avg
FROM read_csv(
   '../Data/job_postings_fact.csv',
  header = true,
  delim = ',',
  quote = '"',
  escape = '"',
  strict_mode = false,
  null_padding = true
);

SELECT '========= loading skills_job_dim table ========' as info;

INSERT INTO skills_job_dim (skill_id,job_id)
SELECT skill_id,job_id
FROM read_csv(
   '../Data/skills_job_dim.csv',
  header = true,
  delim = ',',
  quote = '"',
  escape = '"',
  strict_mode = false,
  null_padding = true
);


SELECT 'Company_dim' as table_name, COUNT(*) as record_count FROM company_dim
UNION ALL
SELECT 'Skills_dim', COUNT(*) FROM skills_dim
UNION ALL
SELECT 'Job_postings_fact', COUNT(*) FROM job_postings_fact
UNION ALL
SELECT 'Skills_job_dim', COUNT(*) FROM skills_job_dim;

SELECT '=========== Company dimension sample =============' as info;
SELECT * from company_dim limit 5;

SELECT '=========== Skills dimension sample =============' as info;
SELECT * from skills_dim limit 5;

SELECT '=========== Job posting fact dimension sample =============' as info;
SELECT * from job_postings_fact limit 5;

SELECT '=========== Skills job dimension sample =============' as info;
SELECT * from skills_job_dim limit 5;