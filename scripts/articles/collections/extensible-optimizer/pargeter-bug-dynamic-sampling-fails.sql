--test case for bug explained at
--https://mikepargeter.wordpress.com/2012/05/01/extensible-optimizer-bug/

create type varchar2_ntt is table of varchar2(100)
/

set serveroutput on;
declare
    x varchar2_ntt := varchar2_ntt('a','b','c');
    y varchar2_ntt;
    z varchar2_ntt := varchar2_ntt('a','b','c','d','e','f','g'
        , 'h','i','j','k','l','m','n');
    procedure print_execution_plan
    is
    begin
        for r in (
            select plan_table_output
            from dbms_xplan.display_cursor(format => 'allstats last note')
        ) loop
            dbms_output.put_line(r.plan_table_output);
        end loop;
    end print_execution_plan;
begin
    select /*+ gather_plan_statistics dynamic_sampling(t 2) */ t.*
    bulk collect into y
    from table(x) t;
    dbms_output.put_line('*******fetched ' || y.count || ' rows');
    print_execution_plan;
    x := z;
    select /*+ gather_plan_statistics dynamic_sampling(t 2) */ t.*
    bulk collect into y
    from table(x) t;
    dbms_output.put_line('*******fetched ' || y.count || ' rows');
    print_execution_plan;
end;
/

drop type varchar2_ntt
/