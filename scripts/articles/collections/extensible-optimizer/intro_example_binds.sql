spool intro_example_output.txt

create type if not exists numbers_nt as table of number
/

set serveroutput on;
declare
    l_x numbers_nt;
    l_y numbers_nt;
    
    cursor c(p_x in numbers_nt, p_y in numbers_nt) is
    select /*+ gather_plan_statistics dynamic_sampling (nt_x 10) */
        nt_x.column_value as x
    from 
        table(p_x) nt_x
        where nt_x.column_value in (
            select /*+ dynamic_sampling (nt_y 10) */
            nt_y.column_value
            from table(p_y) nt_y);
    
    type t_rows is table of c%rowtype;
    t t_rows;
    
    procedure print_cursor
    is
    begin
        for r in (
            select plan_table_output
            from dbms_xplan.display_cursor(format => 'allstats last note')
            ) loop
            
            dbms_output.put_line(r.plan_table_output);
        end loop;
    end print_cursor;    
begin

    l_x := numbers_nt(for i in 1..42 sequence => i);
    l_y := numbers_nt(for i in 1..7 sequence => i);

    open c(l_x, l_y);
    fetch c bulk collect into t;
    close c;
    dbms_output.put_line('fetched ' || t.count || ' rows');
    print_cursor;

    l_x := numbers_nt(for i in 1..7000 sequence => i);
    l_y := numbers_nt(for i in 1..42 sequence => i);

    open c(l_x, l_y);
    fetch c bulk collect into t;
    close c;
    dbms_output.put_line('fetched ' || t.count || ' rows');
    print_cursor;    
end;
/

drop type if exists numbers_nt
/

spool off