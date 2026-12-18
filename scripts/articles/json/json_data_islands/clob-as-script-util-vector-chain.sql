set feedback off
set serveroutput on
set pagesize 0


begin
    dbms_output.put_line(q'!
select
    !');

end;
/

create macro mjsonChunkSpec(
    chunkBy in varchar2 default 'words', max# in number default 100, splitBy varchar2 default 'none', splitCustomList in json default null
) as
(
select json{
    'by' : chunkBy, 'max' : max#, 'split' : splitBy, 'custom_list' : splitCustomList
    absent on null}
)
/

drop macro mToChunks;
drop macro mSampleTExt;

create macro mToChunks(inputValue in clob,
    chunkBy in varchar2 default 'words', max# in number default 100, splitBy varchar2 default 'none', splitCustomList in json default null
) as

            select
                 json_value(c.column_value, '$.chunk_id.number()') as chunk#
                 , count(*) over () as chunkCount
                 , json_value(c.column_value, '$.chunk_offset.number()') as offset
                 , json_value(c.column_value, '$.chunk_length.number()') as chunksize
                 , json_value(c.column_value, '$.chunk_data.string()') as chunk_text
            from 
                --vector_chunks(b.input by words max 10 split by custom('!')) c
                dbms_vector_chain.utl_to_chunks(inputValue
                , 
                (select MjsonChunkSpec(chunkBy,max#, splitBy, splitCustomList))
                    ) c
/

create or replace macro mSampleText(startText in varchar2, factor in number default 10) as
(
select to_clob(
    rpad(startText, length(startText) * factor, startText)) as sampleText
)
/

select c.*
from
    (select mSampleText('hello sun!',1000) as sampleText) s
    cross apply (
    select * 
    from mToChunks(s.sampletext)) c
/


select c.*
from mToChunks(
    (select mSampleText('goodnight moon.',1000) )
    ) c
/


select *
from mToChunks(
    rpad('...',1000,'revise, test and repeat.'))
    /


with
function jsonChunkSpec (
    chunkBy in varchar2 default 'words', max# in number default 100, splitBy varchar2 default 'none', splitCustomList in json default null
) return varchar2 sql_macro(scalar)
is
begin
return q'~
(
select json{
    'by' : chunkBy, 'max' : max#, 'split' : splitBy, 'custom_list' : splitCustomList
    absent on null}
)
~';

end jsonChunkSpec;
--select jsonChunkSpec('characters',12, 'custom', json['!'])
--/
base as (
    select 
        to_clob(rpad(base_text,length(base_text) * 99, base_text)) as input
        , length(base_text) * 3 as max_chunk
    from (
        select 
            '99 red balloons!' as base_text
        --from dual
        )
), split_chunks as (
            select
                 json_value(c.column_value, '$.chunk_id.number()') as chunk#
                 , count(*) over () as chunkCount
                 , json_value(c.column_value, '$.chunk_offset.number()') as offset
                 , json_value(c.column_value, '$.chunk_length.number()') as chunksize
                 , json_value(c.column_value, '$.chunk_data.string()') as chunk_text
            from 
                base b
                cross apply 
                --vector_chunks(b.input by words max 10 split by custom('!')) c
                dbms_vector_chain.utl_to_chunks(b.input
                , 
                (select MjsonChunkSpec('words',b.max_chunk, 'custom', json['!']))
--                (
--                select json{
--                    'by' : 'words', 'max' : b.max_chunk, 'split' : 'custom', 'custom_list' : ['!'] --json_array('!')
--                    }
--                )
                    ) c
) select * from split_chunks;
/
), get_chunks as (
        select s.chunk#, s.chunksize, s.offset, s.chunk_text
            , json{s.chunk#, s.chunkCount, s.chunkSize, s.offset} as chunk_info
        from split_chunks s --split_chunks
), script_chunks as (
    select
        g.chunk#, g.chunk_info, g.chunk_text
        , case when g.chunk# > 1 then '|| ' end 
        || q'~to_clob(q'[~' || g.chunk_text || q'~]')~' 
        || ' --' || g.chunk_info
        as chunk_script
    from get_chunks g --get_chunks
)
select chunk_script
from script_chunks
order by chunk#
/

begin
    dbms_output.put_line(q'!
as input
--from dual
/
!');

end;
/

set feedback on



