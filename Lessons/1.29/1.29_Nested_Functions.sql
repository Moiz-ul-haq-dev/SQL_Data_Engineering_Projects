select
  ['python',
  'sql',
  'r'] as skills_array;


with
  skills as (
    select
      'python' as skill
    union all
    select
      'sql'
    union all
    select
      'r'
  ),
  skills_array as (
    select
      array_agg(
        skill
        order by
          skill
      ) as skills
    from
      skills
  )
select
  skills [1] as first_skill,
  skills [2] as second_skill,
  skills [3] as third_skill
from
  skills_array;


select
{skill: 'python',
  type: 'programming'}as skills;


with
  skills_struct as (
    select
      struct_pack(skill: = 'python', type: = 'programming') as s
  )
select
  s.skill,
  s.type
from
  skills_struct;


with
  skills_table as (
    select
      'python' as skills,
      'programming' as types
    union all
    select
      'sql',
      'query language'
    union all
    select
      'r',
      'programming'
  )
select
  struct_pack(skill: = skills, type: = types)
from
  skills_table;


with
  skills_table as (
    select
      'python' as skills,
      'programming' as types
    union all
    select
      'sql',
      'query language'
    union all
    select
      'r',
      'programming'
  ),
  skills_struct_array as (
    select
      array_agg(struct_pack(skill: = skills, type: = types)) as array_struct
    from
      skills_table
  )
select
  array_struct [1],
  array_struct [2],
  array_struct [3]
from
  skills_struct_array;


with
  skills_map as (
    select
      map{'skill': 'programming',
      'type': 'sql'}as skills_type
  )
select
  skills_type ['skill'],
  skills_type ['type']
from
  skills_map;


with
  raw_skills_json as (
    select
      '[
     {"skill": "programming", "type" : "sql"},
     {"skill": "typescript", "type" : "sql"},
     {"skill": "excel", "type" : "sql"}
    ]':: json as skills_json
  ) -- select *
  -- from raw_skills_json;
select
  array_agg(
    struct_pack(
      skill: = json_extract_string(e.value, '$.skill'),
      type: = json_extract_string(e.value, '$.type')
    )
    order by
      json_extract_string(e.value, '$.skill')
  ) as skills_struct_array
from
  raw_skills_json,
  json_each(skills_json) as e;


create
or replace temp table job_skills_array as
select
  jpf.job_id,
  jpf.job_title_short,
  jpf.salary_year_avg,
  array_agg(sd.skills) as skills_array
from
  job_postings_fact as jpf
  left join skills_job_dim as sjd on jpf.job_id = sjd.job_id
  left join skills_dim as sd on sjd.skill_id = sd.skill_id
group by
  all;


with
  flat_skills as (
    select
      job_id,
      job_title_short,
      salary_year_avg,
      unnest(skills_array) as skill
    from
      job_skills_array
  )
select
  skill,
  median(salary_year_avg) as median_salary
from
  flat_skills
group by
  skill
order by
  median_salary desc;


create
or replace temp table job_skills_array_struct as
select
  jpf.job_id,
  jpf.job_title_short,
  jpf.salary_year_avg,
  array_agg(
    struct_pack(skill_type:= sd.type, skill_name:= sd.skills)
  ) as skills_type
from
  job_postings_fact as jpf
  left join skills_job_dim as sjd on jpf.job_id = sjd.job_id
  left join skills_dim as sd on sjd.skill_id = sd.skill_id
group by
  all;


select
  job_id,
  job_title_short,
  salary_year_avg,
  unnest(skills_type).skill_type as skill_type,
  unnest(skills_type).skill_name as skill_name
from
  job_skills_array_struct;


with
  flat_skills as (
    select
      job_id,
      job_title_short,
      salary_year_avg,
      unnest(skills_type).skill_type as skill_type,
      unnest(skills_type).skill_name as skill_name
    from
      job_skills_array_struct
  )
select
  skill_type,
  median(salary_year_avg) as median_salary
from
  flat_skills
group by
  skill_type
order by
  median_salary desc;