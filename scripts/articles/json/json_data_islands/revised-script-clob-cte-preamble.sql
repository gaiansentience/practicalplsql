set feedback off
column chunk_script format a4000
set serveroutput on
set pagesize 0
set long 4000

spool ./test-script-clob-preamble.sql
--begin
--    dbms_output.put_line(q'!
--with base(input) as (
--    select
--    !');
--end;
--/

        

with base as (
    select --1009
        to_clob(rpad(base_text,length(base_text) * 99, base_text)) 
--        to_clob(rpad('!',3905, '99 red balloons!')) 
--        || to_clob(rpad('!',3905, '99 rue balloons!')) 
--        || to_clob(rpad('!',3905, '99 red balloons!')) 
--        || to_clob(rpad('!',3905, '99 rue balloons!')) 
--        || to_clob(rpad('!',3905, '99 red balloons!')) 
--        || to_clob(rpad('!',3905, '99 red balloons!')) 
--        || to_clob(rpad('!',3905, '99 rue balloons!')) 
--        || to_clob(rpad('!',3905, '99 red balloons!')) 
--        || to_clob(rpad('!',3905, '99 red balloons!')) 
--        || to_clob(rpad('!',3905, '99 rue balloons!')) 
--        || to_clob(rpad('!',3905, '99 red balloons!')) 

        as input
        , length(base_Text) as script_linesize
    from (
        select 
            '99 red balloons! 99 luftballons!  ' as base_text
           -- , 34 as script_linesize
        --from dual
        )
    
), size_input as (
    select 
        i.input_value, i.max_chunksize
        , dbms_lob.getlength(i.input_value) as input_length
        , length(i.input_value) as simple_length
    from (
        select 
            input as input_value
            , script_linesize as max_chunksize 
        from base
        ) i
--) select * from size_input;
), define_chunks as (
    select 
        s.input_value, pos.chunk#, max(pos.chunk#) over () as chunkCount, pos.offset
        , least(s.max_chunksize, s.input_length - pos.offset + 1) as chunkSize
        , dbms_lob.substr(
            s.input_value
            , least(s.max_chunksize, s.input_length - pos.offset + 1)
            , pos.offset) as chunk_text
    from 
        size_input s
        cross apply (
            select 
                level as chunk#
                , (level - 1) * s.max_chunksize + 1 as offset 
            connect by level <= ceil(s.input_length/s.max_chunksize)
            ) pos
--) select * from define_chunks;
), get_chunks as (
    select 
        d.chunk#, d.chunkCount, d.chunksize, d.offset, d.chunk_text
--        , dbms_lob.substr(d.input_value, d.chunksize, d.offset) as chunk_text
        , json{'chunk' value d.chunk# || ' of ' || d.chunkcount, d.chunkSize, d.offset} as chunk_info
    from define_chunks d
--) select * from get_chunks;
), script_chunks as (
    select
        g.chunk#--, g.chunkCount--, g.chunk_info, g.chunk_text
        , case when g.chunk# > 1 then '|| ' end 
        || q'~to_clob(q'[~' || g.chunk_text || q'~]')~' 
        || ' --' || g.chunk_info
        as chunk_script
    from get_chunks g
    union all 
    select 0 as chunk#--, null as chunkCount --, null as chunk_info, null as chunk_text
    , '
with base as (
    select 
' as chunk_script
    union all
    select (select chunkCount from define_chunks fetch first row only) + 1 as chunk#--, null as chunk_info, null as chunk_text
    , '
as input 
--from dual
) 
select input 
from base
/
' as chunk_script
)
select chunk_script
from script_chunks
order by chunk#
/


--begin
--    dbms_output.put_line(q'!
--    as input
--)
--select input 
--from base
--/
--    !');
--end;
--/


spool off

set feedback on