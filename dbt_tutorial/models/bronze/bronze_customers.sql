{{ config(materialized='table', schema='bronze') }}
select 
    *
from 
    {{ source('source', 'dim_customer') }}
    