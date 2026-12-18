spool intro_example_output.txt

create type if not exists numbers_nt as table of number
/

set serveroutput on;
declare
    
    cursor c is
    select /*+ gather_plan_statistics dynamic_sampling (nt_x 4) */
        nt_x.column_value as x
    from 
        table(
            numbers_nt(6, 7, 42)
        ) nt_x
        where nt_x.column_value in (
            select /*+ dynamic_sampling (nt_y 4) */
            nt_y.column_value
            from table(
                numbers_nt(1, 42)
            ) nt_y);
    
    type t_rows is table of c%rowtype;
    t t_rows;
    
    procedure print_cursor
    is
    begin
        for r in (
            select plan_table_output
            from dbms_xplan.display_cursor(format => 'allstats last')
            ) loop
            
            dbms_output.put_line(r.plan_table_output);
        end loop;
    end print_cursor;    
begin

    open c;
    fetch c bulk collect into t;
    close c;
    dbms_output.put_line('fetched ' || t.count || ' rows');
    print_cursor;

end;
/

drop type if exists numbers_nt
/

spool off