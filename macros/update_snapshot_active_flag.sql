{% macro update_snapshot_active_flag(snapshot_table) %}

update {{snapshot_table}}
   set IS_ACTIVE = case
     when DBT_VALID_TO is null then TRUE
          else FALSE
        end;

{% endmacro %}