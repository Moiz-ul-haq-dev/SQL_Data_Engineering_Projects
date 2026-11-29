-- Creates a three-element array directly from a list of skill names.
select
  ['python',
  'sql',
  'r'] as skills_array;


-- Builds the same skill array through a UNION-based CTE and ARRAY_AGG.
-- The final query selects each array element by its index.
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


-- Demonstrates creation of a DuckDB-style struct literal.
select
{skill: 'python',
  type: 'programming'}as skills;


-- Builds a struct with STRUCT_PACK and selects its named fields.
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


-- Creates a struct for each row in the skills table.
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


-- Aggregates struct rows into an array and selects individual elements.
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


-- Demonstrates a key-value map and retrieves values by key.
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


-- Extracts JSON objects into structs and aggregates them into an ordered array.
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


-- Creates a temporary table containing one row per job and an aggregated skill array.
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


-- Flattens each job's skill array and calculates the median salary per skill.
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


-- Creates a temporary table that aggregates structured skill type and skill name values.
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


-- UNNESTs the struct array so each skill type and skill name appears on a separate row.
select
  job_id,
  job_title_short,
  salary_year_avg,
  unnest(skills_type).skill_type as skill_type,
  unnest(skills_type).skill_name as skill_name
from
  job_skills_array_struct;


-- Flattens structured job skills and calculates the median salary for each skill type.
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