{{
    config(materialized='incremental')

}}
select * from {{
    ref('deptartment_1')
}}