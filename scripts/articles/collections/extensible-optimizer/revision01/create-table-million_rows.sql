drop table if exists million_rows purge
/


create table million_rows(
    id, x, y, code
    , constraint million_rows_pk primary key (id)
) nologging
as
with nbase as (
    select level as n
    connect by level <= 1000
), numeric_base as (
    select
        a.n as x, b.n as y
    from 
        nbase a
        cross join nbase b
), alpha_base as (
    select
        x, y
        , cast(
            lpad(chr(cx), mod(y,42), chr(cx))
            || lpad(chr(cy), mod(x,42), chr(cy))
            as varchar2(100)) as code
    from (
        select
            x, y
            , case 
                when mod(x,52) = 0 then 96 + 26
                when mod(x,52) between 1 and 26 then mod(x, 52) + 64
                else mod(x,26) + 96
            end as cx
            , case
                when mod(y,52) = 0 then 96 + 26
                when mod(y,52) between 1 and 26 then mod(y,52) + 64
                else mod(y,26) + 96
            end as cy
        from numeric_base
        )
    order by dbms_random.value(least(x,y),greatest(x,y))
)
select 
    rownum as id
    , x, y, code
from alpha_base
/

create index million_rows_idx_code on million_rows(code)
nologging
/

exec dbms_stats.gather_table_stats(user,'MILLION_ROWS'); 

select count(*) from million_Rows;