--intro_example.sql
spool intro_example_output.txt

create type numbers_nested_table as table of number
/

set serveroutput on;
declare
    
    cursor c is
    select /*+ gather_plan_statistics */
        nt_x.column_value as x
    from 
        table(
            numbers_nested_table(6, 7, 42)
        ) nt_x
        where nt_x.column_value in (
            select 
            nt_y.column_value
            from table(
                numbers_nested_table(3, 6, 9, 42)
            ) nt_y);
    
    type t_rows is table of c%rowtype;
    t t_rows;
    
begin

    open c;
    fetch c bulk collect into t;
    close c;
    dbms_output.put_line('fetched ' || t.count || ' rows');

    for r in (
        select plan_table_output
        from dbms_xplan.display_cursor(format => 'allstats last note')
    ) loop
        dbms_output.put_line(r.plan_table_output);    
    end loop;

end;
/

drop type numbers_nested_table
/

spool off