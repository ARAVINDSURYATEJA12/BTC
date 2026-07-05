{{ config(
    materialized='incremental',
    incremental_strategy='append',
) }}
with flattened_outputs as (
select 
    tx.hash_key,
    tx.block_timestamp,
    tx.block_number,
    tx.hash_key as tx_hash,  
    tx.is_coinbase as coinbase, 
    f.value:address::string as output_address,
    f.value:value::FLOAT as output_value
from {{ ref('stg_btc') }} as tx,
lateral flatten(input => tx.outputs) f
where f.value:address is not null
{%if is_incremental() %}
and BLOCK_TIMESTAMP >= (select max(BLOCK_TIMESTAMP) from {{ this }})
{% endif %}
)

select 
    hash_key,
    block_timestamp,
    block_number,
    tx_hash,
    coinbase, 
    output_address,
    output_value
 from flattened_outputs