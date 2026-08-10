{{ config(materialized='table', schema='bronze') }}
select 
    *
from 
    {{ source('source', 'fact_returns') }}
    