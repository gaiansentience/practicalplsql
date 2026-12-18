--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427

select banner_full from v$version;

select * from user_objects;
select * from user_associations;

create or replace type numbers_nt as table of number
/

create or replace type strings10_nt as table of varchar2(10 char)
/


create or replace type xstats_o as object (
    "_reserved" number,
    
    static function ODCIGetInterfaces (i out sys.ODCIObjectList) return number,
    
    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in numbers_nt
        ) return number,

    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in strings10_nt
        ) return number,
        
    static function get(
        c in numbers_nt) return numbers_nt,
        
    static function get(
        c in strings10_nt) return strings10_nt
        
    );
/

create or replace type body xstats_o as
    static function ODCIGetInterfaces(i out sys.ODCIObjectList) return number
    is
    begin
        i := sys.ODCIObjectList(sys.ODCIobject('SYS', 'ODCISTATS2'));
        return ODCIConst.success;
    end ODCIGetInterfaces;
    
    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in numbers_nt
    ) return number
    is
    begin
        s := sys.ODCITabFuncStats(c.count);
        return ODCIConst.success;
    end ODCIStatsTableFunction;

    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in strings10_nt
    ) return number
    is
    begin
        s := sys.ODCITabFuncStats(c.count);
        return ODCIConst.success;
    end ODCIStatsTableFunction;

    static function get(
        c in numbers_nt) return numbers_nt
    is
    begin
        return c;
    end get;

    static function get(
        c in strings10_nt) return strings10_nt
    is
    begin
        return c;
    end get;

end;
/


associate statistics with types xstats_o using xstats_o
/

create operator collection_stats
binding 
(numbers_nt) return numbers_nt using xstats_o.get,
(strings10_nt) return strings10_nt using xstats_o.get
/


select column_value
from table(
    numbers_nt(1,2,3,4)
)
/


select column_value
from table(
xstats_o.get(
    numbers_nt(1,2,3,4)
    )
)
/

select sql_id, sql_child_number, prev_sql_id, prev_child_number
from v$session;

select * from dbms_xplan.display_cursor(sql_id => '5yaurap8h97nx', format => 'allstats last');

select column_value
from table(
collection_stats(
    numbers_nt(1,2,3,4)
    )
)
/



select *
from million_rows
where id in (
    select column_value 
    from table(
        numbers_nt(1,3,5)
        )
    )
/    

select * from dbms_xplan.display_cursor();

select * from dbms_xplan.display_cursor(sql_id => '5yaurap8h97nx');

select *
from million_rows
where id in (
    select column_value 
    from table(
        xstats_o.get(
        numbers_nt(1,3,5)
        )
        )
    )
/


select column_value
from table(
    strings10_nt('1','2','3','4')
)
/

select column_value
from table(
xstats_o.get(
    strings10_nt('1','2','3','4')
    )
)
/



--test in plsql 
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
        select c.column_value
        from table(collection_stats(s)) c);
    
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

select *
from dbms_xplan.display_cursor(sql_id => '3bdmmpqfss697', cursor_child_no => 0, format => 'ALLSTATS LAST NOTE')
/

--use cardinality hint in dynamic sql
set serveroutput on;
declare
    type filters_aa is table of strings10_nt index by pls_integer;
    f filters_aa;
    
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    s strings10_nt;
    c sys_refcursor;
    --cursor c is 
    l_sql varchar2(4000) := 'select /*+ query_id_9999942 gather_plan_statistics */ m.*
    from million_rows m
    where m.code in ( /*+ cardinality (c, ##COLLECTION-COUNT##) */
        select c.column_value
        from table(:s) c)';
    
    procedure load_filters(l_rows in number default 0)
    is
        cursor c (n in number) is
        select code
        from million_rows
        where length(code) < 10
        group by code
        order by dbms_random.value(0,1)
        fetch first n + l_rows rows only;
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
    
    exception
    when others then 
    dbms_output.put_line('Error in show_sql_id: ' || sqlerrm);
    end show_sql_id;

    
begin
load_filters(13);

dbms_application_info.set_module('testing-performance','collection-stats');

for i in 1..f.count loop
    
    s := f(i);
    open c for replace(l_sql, '##COLLECTION-COUNT##', s.count) 
    using s;
    fetch c bulk collect into t;
    close c;

    show_sql_id();
    
    dbms_output.put_line('found ' || t.count || ' results');

end loop;


end;
/
--using dynamic sql with cardinality hint forced parse every time and differnet sql ids
--d9y2b9n8az2ms child#0
--found 3 results
--agyv1fwjq5h3u child#0
--found 5 results
--f62k5zap488xh child#0
--found 22 results
--fn3hmaj8dzhz4 child#0
--found 102 results
--1mquv665c9dwv child#0
--found 255 results
--34jwm1gx6m9nw child#0
--found 1458 results

select *
from dbms_xplan.display_cursor(sql_id => 'an20bpkjdy541', cursor_child_no => 0, format => 'ALLSTATS LAST NOTE')
/

select * from v$sql where sql_id = 'an20bpkjdy541';


--use cardinality hint in dynamic sql
set serveroutput on;
declare
    type filters_aa is table of strings10_nt index by pls_integer;
    f filters_aa;
    
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    s strings10_nt;
    c sys_refcursor;
    --cursor c is 
    l_sql varchar2(4000) := 'select /*+ query_id_9999942 gather_plan_statistics */ m.*
    from million_rows m
    where m.code in ( /*+ dynamic_sampling(c, 2) */
        select c.column_value
        from table(:s) c)';
    
    procedure load_filters(l_rows in number default 0)
    is
        cursor c (n in number) is
        select code
        from million_rows
        where length(code) < 10
        group by code
        order by dbms_random.value(0,1)
        fetch first n + l_rows rows only;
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
    
    exception
    when others then 
    dbms_output.put_line('Error in show_sql_id: ' || sqlerrm);
    end show_sql_id;

    
begin
load_filters(999);

dbms_application_info.set_module('testing-performance','collection-stats');

for i in 1..f.count loop
    
    s := f(i);
    open c for l_sql --for replace(l_sql, '##COLLECTION-COUNT##', s.count) 
    using s;
    fetch c bulk collect into t;
    close c;

    show_sql_id();
    
    dbms_output.put_line('found ' || t.count || ' results');

end loop;


end;
/

select *
from dbms_xplan.display_cursor(sql_id => '6y3yjjkr16ggr', cursor_child_no => 0, format => 'ALLSTATS LAST NOTE adaptive')
/

select * from v$sql where sql_id = '6y3yjjkr16ggr';



drop operator collection_stats
/

disassociate statistics from types xstats_o
/

drop type xstats_o
/

