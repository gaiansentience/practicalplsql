select * from v$sql_hint where name in ('CARDINALITY','DYNAMIC_SAMPLING','OPT_ESTIMATE');


create operator collection_stats
binding 
(number, numbers_nt) return numbers_nt using numbers_nt_xstats,
(number, strings10_nt) return strings10_nt using strings10_nt_xstats
/




set serveroutput on;
declare
    type filters_aa is table of strings10_nt index by pls_integer;
    f filters_aa;
    
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    s strings10_nt;
    cursor c is 
    select /*+ query_id_9999942 gather_plan_statistics */ m.*
    from million_rows m
    where m.code in (
        select /* dynamic_statistics (c,2) */ c.column_value
        from table(collection_stats(cardinality(s),s)) c);
    
    procedure load_filters
    is
        cursor c (n in number) is
        select code
        from million_rows
        where length(code) < 10
        group by code
        order by dbms_random.value(0,1)
        fetch first n rows only;
    begin
        for i in 3, 5, 22, 55, 111, 1024 loop
            open c(i);
            fetch c bulk collect into f(f.count + 1);
            close c;
        end loop;
    end load_filters;

    procedure show_sql_id(get_prev in boolean default true) 
    is
    l_sql_id varchar2(100);
    l_child number;
    begin
    
    if get_prev then
    select 
        --sql_id, sql_child_number, 
        prev_sql_id, prev_child_number 
        into l_sql_id, l_child
    from v$session
    where sid =  sys_context('userenv','sid');
    
    else
    
    select 
        sql_id, sql_child_number
        --prev_sql_id, prev_child_number 
        into l_sql_id, l_child
    from v$session
    where sid =  sys_context('userenv','sid');
    
    end if;
    dbms_output.put_line(l_sql_id || ' child#'||l_child);
    
    end show_sql_id;

    
begin
load_filters;

dbms_application_info.set_module('testing-performance','collection-stats');

for i in 1..f.count loop
    
    s := f(i);
    open c;
    fetch c bulk collect into t;
    close c;

    show_sql_id();
    
    dbms_output.put_line('found ' || t.count || ' results');

end loop;


end;
/