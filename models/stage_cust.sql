{{
    config(materialized='table')
}}
select * from {{ ref('cust')}}

