{{
    config(materialized='table')
}}

select *,{{ product_price('price')}} as update_price from {{ref('product')}}