--strings10_nt-example-extensible-stats.sql
spool strings10_nt-example-extensible-stats.txt

@create-type-strings10_nt.sql
@create-procedure-print_execution_plan.sql
@create-function-strings10_nt_stats_function.sql
@create-type-strings10_nt_stats_object.sql
@create-association-strings10_nt_stats_function.sql

set serveroutput on;
declare
    
    cursor c is
    select /*+ gather_plan_statistics */
        nt_x.column_value as x
    from 
        table(
            strings10_nt_stats_function(strings10_nt(6, 7, 42))
        ) nt_x
        where nt_x.column_value in (
            select 
            nt_y.column_value
            from table(
                strings10_nt_stats_function(strings10_nt(3, 6, 9, 42))
            ) nt_y);
    
    type t_rows is table of c%rowtype;
    t t_rows;
    
begin

    open c;
    fetch c bulk collect into t;
    close c;
    dbms_output.put_line('fetched ' || t.count || ' rows');

    print_execution_plan;

end;
/

@drop-association-strings10_nt_stats_function.sql
@drop-type-strings10_nt_stats_object.sql
@drop-function-strings10_nt_stats_function.sql
@drop-procedure-print_execution_plan.sql
@drop-type-strings10_nt.sql

spool off