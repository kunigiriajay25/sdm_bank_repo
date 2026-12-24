{{ 
    config(materialized='incremental')
}}
select distinct * from MYAZURE.PUBLIC.DEPT
where dept_id=101
