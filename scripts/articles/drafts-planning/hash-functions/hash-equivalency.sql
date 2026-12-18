with base as (
    select 
        level as l
        , mod(level,3) as n
        , '"' ||mod(level,5)||'"' as m
        , '"'||(mod(level,5)||'s')||'"' as o
    from dual
    connect by level <= 20
)
select n
    , listagg(m, ',')
        within group (order by m)
        as list_m
    , json_array(
        listagg(distinct o, ',')
        within group (order by o)
        format json) as list_o
    , json_array(
        listagg(distinct m,',' )
        within group (order by m)
        format json) as dlist_m
    , (
        select json_arrayagg(dm format json) 
        from (
            select distinct x.m as dm 
            from base x 
            where x.n = b.n)
        ) as jlist_m
from base b
group by n
/



select dbms_crypto.hash(
    to_clob('abc')
    ,5) as crypto_hash
from dual;

--hash equivalence
select 
    ora_hash('abc'
        , power(2,20) -1
        ) + 1000 as o_hash
    , dbms_utility.get_hash_value(
        'abc'
        , 1000  
        , power(2,20)
        ) as u_hash
from dual;









with 
function to_hash(s in varchar2
) return varchar2 sql_macro(scalar)
is
begin
    return 'ora_hash(s, power(2,20) -1) + 1000';
end to_hash;
select 
    ora_hash(
        'abc'
        , power(2,20) -1
        ) + 1000 as o_hash
    , to_hash('abc') as u_hash
from dual
/


select power(2,20)
from dual;