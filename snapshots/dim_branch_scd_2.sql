{% snapshot dim_branch_scd_2 %}

{{
    config(
        target_database = 'AJJU_LEARN',
        target_schema = 'PUBLIC',
        unique_key = 'BRANCH_ID',
        strategy = 'check',
        check_cols = 'all',
        post_hook = "{{ update_snapshot_active_flag(this) }}"
    )
}}

select * 
from {{ref('stage_branch')}}

{% endsnapshot %}

      