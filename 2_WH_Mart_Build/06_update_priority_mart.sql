-- Step 6: Update priority mart table

-- Update Data Engineer to priority_lvl 1
SELECT '========= Updating priority_roles table ========' as info;

UPDATE
  priority_mart.priority_roles
SET
  priority_lvl = 1
WHERE
  role_name = 'Data Engineer';


-- Add Data Scientist to priority_lvl 3
INSERT INTO
  priority_mart.priority_roles(role_id, role_name, priority_lvl)
VALUES
(4, 'Data Scientist', 3);

SELECT * FROM priority_mart.priority_roles;

SELECT '========= Creating temp source table for priority mart ========' as info;

create
or replace temp table src_priority_jobs as
select
  jpf.job_id,
  jpf.job_title_short,
  cd.name,
  jpf.job_posted_date,
  jpf.salary_year_avg,
  r.priority_lvl,
  current_timestamp as updated_at
from
  job_postings_fact as jpf
  left join company_dim as cd on jpf.company_id = cd.company_id
  inner join priority_mart.priority_roles as r on jpf.job_title_short = r.role_name;


SELECT '========= Batch updating priority_jobs_snapshot table for priority mart ========' as info;

MERGE INTO priority_mart.priority_jobs_snapshot as tgt 
using src_priority_jobs as src 
on tgt.job_id = src.job_id

    when matched and tgt.priority_lvl is distinct from src.priority_lvl then
    update
    set
    priority_lvl = src.priority_lvl,
    updated_at = src.updated_at

    when not matched then 
    insert (
    job_id,
    job_title_short,
    company_name,
    jobs_posted_date,
    salary_year_avg,
    priority_lvl,
    updated_at
    )
    values
    (
        src.job_id,
        src.job_title_short,
        src.name,
        src.job_posted_date,
        src.salary_year_avg,
        src.priority_lvl,
        src.updated_at
    ) 

    when not matched by source then delete;

-- Verify the refreshed snapshot by summarizing remaining jobs by role.
select
  job_title_short,
  count(*) as job_count,
  min(priority_lvl) as priority_lvl,
  min(updated_at) as updated_at
from
  priority_mart.priority_jobs_snapshot
group by
  job_title_short
order by
  job_count desc;