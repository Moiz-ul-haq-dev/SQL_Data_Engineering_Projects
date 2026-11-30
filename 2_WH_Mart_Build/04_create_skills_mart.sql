-- Step 4: Create skills mart table

DROP SCHEMA IF EXISTS skills_mart CASCADE;

CREATE SCHEMA skills_mart;

SELECT '========= loading dim_skills table ========' as info;

CREATE TABLE skills_mart.dim_skills (
    skill_id integer primary key,
    skill varchar,
    type varchar
);

INSERT INTO skills_mart.dim_skills(
    skill_id,
    skill,
    type
)
SELECT
    skill_id,
    skill,
    type
FROM skills_dim;

SELECT '========= loading dim_date_month table ========' as info;

CREATE TABLE skills_mart.dim_date_month (
    month_start_date date primary key,
    year integer,
    month integer,
    quarter integer,
    quarter_name varchar,
    year_quarter varchar
);

INSERT INTO skills_mart.dim_date_month(
    month_start_date,
    year,
    month,
    quarter,
    quarter_name,
    year_quarter
)
SELECT DISTINCT
    DATE_TRUNC('month', job_posted_date) AS month_start_date,
    EXTRACT(year from job_posted_date) as year,
    EXTRACT(month from job_posted_date) as month,
    EXTRACT(quarter from job_posted_date) as quarter,
    'Q-' || EXTRACT(quarter from job_posted_date)::varchar as quarter_name,
    EXTRACT(year from job_posted_date)::varchar || '-Q' || EXTRACT(quarter from job_posted_date)::varchar as year_quarter
FROM job_postings_fact
ORDER BY month_start_date;

SELECT '========= loading fact_skills_demand_monthly table ========' as info;

CREATE TABLE skills_mart.fact_skills_demand_monthly (
    skill_id                            integer,
    month_start_date                    date,
    job_title_short                     varchar,
    postings_count                      integer,
    remote_postings_count               integer,
    health_insurance_postings_count     integer,
    no_degree_mention_postings_count    integer,
    primary key (skill_id,month_start_date,job_title_short),
    foreign key (skill_id) references skills_mart.dim_skills(skill_id),
    foreign key (month_start_date) references skills_mart.dim_date_month(month_start_date)
);

INSERT INTO skills_mart.fact_skills_demand_monthly (
    skill_id,
    month_start_date,
    job_title_short,
    postings_count,
    remote_postings_count,
    health_insurance_postings_count,
    no_degree_mention_postings_count    
)
WITH job_postings_prep as (
    SELECT 
        sjd.skill_id,
        DATE_TRUNC('month', jpf.job_posted_date) AS month_start_date,
        jpf.job_title_short,
        -- convert boolean flags to 1 & 0
        CASE WHEN jpf.job_work_from_home=true then 1 else 0 end as is_remote,
        CASE WHEN jpf.job_health_insurance=true then 1 else 0 end as has_health_insurance,
        CASE WHEN jpf.job_no_degree_mention=true then 1 else 0 end as no_degree_mentioned
    FROM job_postings_fact as jpf
    INNER JOIN skills_job_dim as sjd
        ON jpf.job_id = sjd.job_id
)
SELECT 
    skill_id,
    month_start_date,
    job_title_short,
    COUNT(*) AS postings_count,
    SUM(is_remote) as remote_postings_count,
    SUM(has_health_insurance) as health_insurance_postings_count,
    SUM(no_degree_mentioned) as no_degree_mention_postings_count
FROM job_postings_prep
GROUP BY ALL
ORDER BY skill_id, month_start_date, job_title_short;


SELECT 'Skill Dimension' as table_name , COUNT(*) AS record_count FROM skills_mart.dim_skills
UNION ALL
SELECT 'Date Month Dimension' as table_name , COUNT(*) AS record_count FROM skills_mart.dim_date_month
UNION ALL
SELECT 'Skill Demand Fact' as table_name , COUNT(*) AS record_count FROM skills_mart.fact_skills_demand_monthly;


SELECT '=========== Skill dimension sample =============' as info;
SELECT * from skills_mart.dim_skills limit 5;

SELECT '=========== Date Month dimension sample =============' as info;
SELECT * from skills_mart.dim_date_month limit 5;

SELECT '=========== Skill Demand Fact sample =============' as info;
SELECT * from skills_mart.fact_skills_demand_monthly limit 5;