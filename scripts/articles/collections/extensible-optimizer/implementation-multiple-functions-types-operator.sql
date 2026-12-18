--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427
--disable result cache and parallel query on autonomous data warehouse
alter session set result_cache_mode = manual;
alter session disable parallel query;

set pagesize 1000

create or replace function numbers_nt_stats_function (
    c in numbers_nt
    ) return numbers_nt
is
begin
    return c;
end numbers_nt_stats_function;
/

create or replace function strings10_nt_stats_function (
    c in strings10_nt
    ) return strings10_nt
is
begin
    return c;
end strings10_nt_stats_function;
/

create or replace type numbers_nt_stats_object as object (
    "_reserved" number,
    
    static function ODCIGetInterfaces (
        i out sys.ODCIObjectList
        ) return number,
    
    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in numbers_nt
        ) return number
    );
/

create or replace type body numbers_nt_stats_object as

    static function ODCIGetInterfaces(
        i out sys.ODCIObjectList
        ) return number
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

end;
/

create or replace type strings10_nt_stats_object as object (
    "_reserved" number,
    
    static function ODCIGetInterfaces (
        i out sys.ODCIObjectList
        ) return number,
    
    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in strings10_nt
        ) return number
    );
/

create or replace type body strings10_nt_stats_object as
    static function ODCIGetInterfaces(
        i out sys.ODCIObjectList
        ) return number
    is
    begin
        i := sys.ODCIObjectList(sys.ODCIobject('SYS', 'ODCISTATS2'));
        return ODCIConst.success;
    end ODCIGetInterfaces;
    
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

end;
/



associate statistics with functions numbers_nt_stats_function using numbers_nt_stats_object
/

associate statistics with functions strings10_nt_stats_function using strings10_nt_stats_object
/

create operator collection_stats
binding 
(numbers_nt) return numbers_nt using numbers_nt_stats_function,
(strings10_nt) return strings10_nt using strings10_nt_stats_function
/



select /*+ gather_plan_statistics */ 
    c.column_value
from 
    table(
        numbers_nt(1,2,3,4)
        ) c
/

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/

select /*+ gather_plan_statistics */ 
    c.column_value
from 
    table(
        numbers_nt_stats_function(
            numbers_nt(1,2,3,4))) c
/

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/


select /*+ gather_plan_statistics */ 
    c.column_value
from 
    table(
        collection_stats(
            numbers_nt(1,2,3,4))) c
/


select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/




select /*+ gather_plan_statistics */ 
    m.*
from million_rows m
where m.id in (
    select c.column_value 
    from 
        table(
            numbers_nt(1,3,5)
        ) c
    )
/    

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/


select /*+ gather_plan_statistics */ *
from million_rows
where id in (
    select c.column_value 
    from table(
        numbers_nt_stats_function(
        numbers_nt(1,3,5)
        )
        ) c
    )
/   

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/


select /*+ gather_plan_statistics */ column_value
from table(
    strings10_nt('1','2','3','4')
)
/

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/

select /*+ gather_plan_statistics */ column_value
from table(
    strings10_nt_stats_function(
        strings10_nt('1','2','3','4')
    )
    )
/

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/

select /*+ gather_plan_statistics */ *
from million_rows
where code in (
    select column_value
    from table(
        strings10_nt('AI','ai','Au','ok','zzzz')
        )
)
/

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/

select /*+ gather_plan_statistics */ *
from million_rows
where code in (
    select column_value
    from table(
            strings10_nt_stats_function(
                strings10_nt('AI','ai','Au','ok','zzzz')
            )
        )
    )
/

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/

select /*+ gather_plan_statistics */ *
from million_rows
where code in (
    select column_value
    from table(
            collection_stats(
                strings10_nt('AI','ai','Au','ok','zzzz')
            )
        )
    )
/

select *
from dbms_xplan.display_cursor(format => 'ALLSTATS LAST')
/
set serveroutput on;
declare
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    s strings10_nt := strings10_nt('AI','ai','Au','ok','zzzz','aaaa');    
begin

dbms_application_info.set_module('testing-performance','collection-stats');

select /*+ query_id_1234 */ m.*
bulk collect into t
from million_rows m
where code in (
    select c.column_value
    from table(collection_stats(s)) c);
    
dbms_output.put_line('found ' || t.count || ' results');

end;
/

select * from v$sql
where instr(sql_text, 'query_id_1234') > 0;

select *
from dbms_xplan.display_cursor(sql_id => 'f5cus283a9n2m', format => 'ALLSTATS LAST')
/

set serveroutput on;
declare
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    s strings10_nt := strings10_nt('AI','ai','Au','ok','zzzz','aaaa');    
begin

dbms_application_info.set_module('testing-performance','collection-stats');

select /*+ query_id_12345 dynamic_sampling (c 2) */ m.*
bulk collect into t
from million_rows m
where code in (
    select c.column_value
    from table(s) c);
    
dbms_output.put_line('found ' || t.count || ' results');

end;
/

select * from v$sql
where instr(sql_text, 'query_id_12345') > 0;

select *
from dbms_xplan.display_cursor(sql_id => '8rzv1fbxms7xg', format => 'ALLSTATS LAST')
/


set serveroutput on;
declare
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    s strings10_nt := strings10_nt('aaaa','qqqq','cccccc','ddd','eee','fffff','gggg','hhh','iiii');    
begin

dbms_application_info.set_module('testing-performance','collection-stats');

select /*+ query_id_123456 */ m.*
bulk collect into t
from million_rows m
where code in (
    select /*+ dynamic_sampling (c 2) */ c.column_value
    from table(s) c);
    
dbms_output.put_line('found ' || t.count || ' results');

end;
/

select * from v$sql
where instr(sql_text, 'query_id_123456') > 0;

select *
from dbms_xplan.display_cursor(sql_id => 'c5rd00nthsg5t', format => 'ALLSTATS LAST')
/

set serveroutput on;
declare
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    s strings10_nt := strings10_nt('aaaa','qqqq','cccccc','ddd','eee','fffff','gggg','hhh','iiii');    
begin

dbms_application_info.set_module('testing-performance','collection-stats');

select /*+ query_id_1234567 gather_plan_statistics */ m.*
bulk collect into t
from million_rows m
where code in (
    select  c.column_value
    from table(collection_stats(s)) c);
    
dbms_output.put_line('found ' || t.count || ' results');

end;
/

select * from v$sql
where instr(sql_text, 'query_id_1234567') > 0;

select *
from dbms_xplan.display_cursor(sql_id => '9b4v7rgx5t23g', format => 'ALLSTATS LAST')
/

set serveroutput on;
declare
    type rows_nt is table of million_rows%rowtype;
    t rows_nt;
    sx strings10_nt := strings10_nt('aaaa','qqqq','cccccc','ddd','eee','fffff','gggg','hhh','iiii');   
    s strings10_nt := strings10_nt('aaaa','qqqq','cccccc');--,'ddd','eee','fffff','gggg','hhh','iiii');   
    cursor c is 
    select /*+ query_id_99999 gather_plan_statistics */ m.*
    from million_rows m
    where m.code in (
        select /*+dynamic_statistics (c,2) */ c.column_value
        from table(s) c);
    
begin

dbms_application_info.set_module('testing-performance','collection-stats');

open c;
fetch c bulk collect into t;
close c;

    
dbms_output.put_line('found ' || t.count || ' results');

end;
/

select * from v$sql
where instr(sql_text, 'query_id_99999') > 0
and sql_text like 'SELECT%'
and instr(sql_text, 'v$sql') = 0;

select *
from dbms_xplan.display_cursor(sql_id => '3gf8dhkmxfrwa', cursor_child_no => 1, format => 'ALLSTATS LAST NOTE')
/

select max(id) as id, code
from million_rows
where length(code) < 10
group by code
order by dbms_random.value(0,1)
fetch first 3 rows only;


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

select sql_id, sql_child_number, prev_sql_id, prev_child_number from v$session
where sid =  sys_context('userenv','sid');


select * from v$sql
where instr(sql_text, 'query_id_9999942') > 0
--and sql_text like '%select%'
and instr(sql_text, 'v$sql') = 0;

select *
from dbms_xplan.display_cursor(sql_id => '3bdmmpqfss697', cursor_child_no => 0, format => 'ALLSTATS LAST NOTE')
/




disassociate statistics from functions numbers_nt_stats_function
/

disassociate statistics from functions strings10_nt_stats_function
/

drop operator collection_stats
/


drop function numbers_nt_stats_function
/

drop function strings10_nt_stats_function
/

drop type numbers_nt_stats_object
/

drop type strings10_nt_stats_object
/

select * from user_associations;