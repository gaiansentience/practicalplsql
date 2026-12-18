create or replace procedure print_execution_plan
is
    cursor c is
    select plan_table_output
    from dbms_xplan.display_cursor(format => 'allstats last note');
begin

    for r in c loop
        dbms_output.put_line(r.plan_table_output);
    end loop;

end print_execution_plan;
/

