

select *
from million_rows
where id in (
    select column_value 
    from table(
        numbers_nt(1,3,5)
        )
    )
/    


select /*+ gather_plan_statistics */ m.*
from million_rows m
where id in (
    select column_value 
    from table(
        collection_stats(numbers_nt(1,3,5, 8, 15, 11))
        )
    )
/    

select * from dbms_xplan.display_cursor();

select /*+ gather_plan_statistics */ m.*
from million_rows m
join (
    select column_value 
    from table(
        collection_stats(numbers_nt(1,3,5, 8, 15, 11, 101,102,203,305,444,555,666,777,888))
        )
    ) cc on m.id = cc.column_value
/    


select * from dbms_xplan.display_cursor(); -- 'plan_table_output'

set serveroutput on;
declare
s numbers_nt := numbers_nt(1,3,5,111);
cc sys_refcursor;
cursor c is
select /*+ gather_plan_statistics */ m.*
from million_rows m
join (
    select column_value 
    from table(
        collection_stats(numbers_nt(1,3,5, 8, 15, 11, 101,444,555,666,777,888))
        )
    ) cc on m.id = cc.column_value;

cursor c_bind is
select /*+ gather_plan_statistics */ m.*
from million_rows m
join (
    select column_value 
    from table(
        collection_stats(s)--1,3,5, 8, 15, 11, 101,444,555,666,777,888))
        )
    ) cc on m.id = cc.column_value;


type t_nt is table of million_rows%rowtype;
t t_nt;

begin

open c;
fetch c bulk collect into t;
close c;

dbms_output.put_line('fetched ' || t.count || ' rows');

print_cursor;

open c_bind;
fetch c_bind bulk collect into t;
close c_bind;

dbms_output.put_line('fetched ' || t.count || ' rows');

print_cursor;


end;
/


create or replace procedure print_cursor
is
cursor c is
select plan_table_output
from dbms_xplan.display_cursor();

begin

for r in c loop
    dbms_output.put_line(r.plan_table_output);
end loop;

end print_cursor;
/


