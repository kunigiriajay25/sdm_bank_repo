{% macro fact_loans_stage() %}
    {% set copy_sql %}
            create or replace table fact_loans_macro
            using template(
                select array_agg(object_construct(*))
                from table(
                    INFER_SCHEMA(
                        LOCATION    => '@S3_STAGE/fact_loans_20261212091313.txt ',
                        FILE_FORMAT => 'my_csv_infer_format',
                        IGNORE_CASE => TRUE
                )
         )
    )
    {% endset %}
    {% set result = run_query(copy_sql) %}

    {% set copy_data %}
             copy into fact_loans_macro
             from @S3_STAGE/fact_loans_20261212091313.txt
             FILE_FORMAT = (format_name = 'my_csv_infer_format')
            ON_ERROR = 'ABORT_STATEMENT'
            MATCH_BY_COLUMN_NAME = CASE_INSENSITIVE;
    {% endset %}
    {% set result = run_query(copy_data) %}

    {% set truncate_sql %}
            truncate table fact_loans_derived
    {% endset %}
    {% set result = run_query(truncate_sql)%}

    {% set load_derived %}
        insert into fact_loans_derived
        (
            LOAN_FACT_SK
            ,LOAN_ID
            ,SNAPSHOT_DATE_SK
            ,ACCOUNT_SK
            ,CUSTOMER_SK
            ,BRANCH_SK
            ,PRODUCT_SK
            ,DISBURSEMENT_DATE
            ,MATURITY_DATE
            ,SANCTIONED_AMT
            ,DISBURSED_AMT
            ,PRINCIPAL_OUTSTANDING_AMT
            ,INTEREST_DUE_AMT
            ,EMI_AMT
            ,INTEREST_RATE_PCT
            ,DAYS_PAST_DUE
            ,LOAN_STATUS
            ,IS_NPA
            ,CREATED_AT 
            ,LOAD_TIMESTAMP
        )
        select * ,current_timestamp as LOAD_TIMESTAMP from fact_loans_macro
    {% endset %}
    {% set result = run_query(load_derived)%}

    {% set delete_sql %}
            delete table fact_loan where load_id in (select load_id from fact_loans_derived)
    {% endset %}
    {% set result = run_query(delete_sql)%}

    {% set insert_fact %}
            insert into fact_loan
            (
                LOAN_FACT_SK
                ,LOAN_ID
                ,SNAPSHOT_DATE_SK
                ,ACCOUNT_SK
                ,CUSTOMER_SK
                ,BRANCH_SK
                ,PRODUCT_SK
                ,DISBURSEMENT_DATE
                ,MATURITY_DATE
                ,SANCTIONED_AMT
                ,DISBURSED_AMT
                ,PRINCIPAL_OUTSTANDING_AMT
                ,INTEREST_DUE_AMT
                ,EMI_AMT
                ,INTEREST_RATE_PCT  
                ,DAYS_PAST_DUE
                ,LOAN_STATUS
                ,IS_NPA
                ,CREATED_AT
                ,CREATED_DATE
                ,UPDATED_DATE
            )
            select 
                LOAN_FACT_SK
                ,LOAN_ID
                ,SNAPSHOT_DATE_SK
                ,ACCOUNT_SK
                ,CUSTOMER_SK
                ,BRANCH_SK
                ,PRODUCT_SK
                ,DISBURSEMENT_DATE
                ,MATURITY_DATE
                ,SANCTIONED_AMT
                ,DISBURSED_AMT
                ,PRINCIPAL_OUTSTANDING_AMT
                ,INTEREST_DUE_AMT
                ,EMI_AMT
                ,INTEREST_RATE_PCT  
                ,DAYS_PAST_DUE
                ,LOAN_STATUS
                ,IS_NPA
                ,CREATED_AT
                ,current_timestamp as CREATED_DATE
                ,current_timestamp as updated_date 
                from fact_loans_derived
        {% endset %}
        {% set result = run_query(delete_sql)%}


{% endmacro %}

