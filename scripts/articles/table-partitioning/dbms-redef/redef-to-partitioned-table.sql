
exec dbms_session.set_identifier('einstein');

select dbms_session.get_identifier() from dual;

select sys_context('userenv','client_identifier')
from dual;

select userenv('sessionid')
from dual;


create table t_parent(
    id int constraint t_parent_pk primary key,
    info varchar2(20) constraint t_parent_uk unique
)
/

create table t_child(
    id int constraint t_child_pk primary key,
    parent_id int constraint t_child_fk_t_parent
    references t_parent(id),
    info varchar2(20),
        extra_col varchar2(40)
)
/

select compression, compress_for
from user_tables where table_name = 'T_CHILD';

alter table t_child move nocompress;

--unused columns?  dbms_redef should ignore? yes  or use redef to move the table first
alter table t_child set unused column extra_col;
alter table t_child drop unused columns checkpoint 100;

create index t_child_idx_parent_id on t_child(parent_id);

create table t_gchild(
    id int constraint t_gchild_pk primary key,
    child_id int constraint t_gchild_fk_t_child
    references t_child(id),
    info varchar2(20)
)
/

begin

insert into t_parent (id, info)
select level as id, 'info ' || level as info
from dual
connect by level < 100;

insert into t_child (id, parent_id,info)
select level as id, mod(level,99)+1 as parent_id, 'info' || level as info
from dual 
connect by level < 1000;

insert into t_gchild(id, child_id, info)
select level as id, mod(level,999)+1 as child_id, 'info' || level as info
from dual 
connect by level < 10000;

commit;

end;
/

drop table t_child_temp purge;
drop materialized view t_child_temp;

create table t_child_temp(
    id int,-- constraint t_child_pk primary key,
    parent_id int, -- constraint t_child_fk_t_parent references t_parent(id),
    info varchar2(20)
) partition by hash(parent_id)
partitions 4
/
create index child_table_parent_id on t_child_temp(parent_id)
local
/

set serveroutput on;
declare
l_err pls_integer;
begin

    dbms_redefinition.start_redef_table(user, 'T_CHILD', 'T_CHILD_TEMP'
        , options_flag => dbms_redefinition.cons_use_pk
        , enable_rollback => true);

    dbms_redefinition.copy_table_dependents(user, 'T_CHILD', 'T_CHILD_TEMP'
        , copy_indexes => 0,
        copy_constraints => true, num_errors => l_err);

    dbms_output.put_line('copy table dependents error count: ' || l_err);
    
    dbms_redefinition.finish_redef_table(user, 'T_CHILD', 'T_CHILD_TEMP');
end;
/

select * from t_child_temp;

update t_child set info = initcap(info);
commit;

exec dbms_redefinition.sync_interim_table(user, 'T_CHILD', 'T_CHILD_TEMP');


-- rollback --tmp foreign keys pointing to table may not be removed
exec dbms_redefinition.rollback(user, 'T_CHILD', 'T_CHILD_TEMP');

-- finalize:  
exec dbms_redefinition.abort_rollback(user, 'T_CHILD', 'T_CHILD_TEMP');


drop table t_gchild purge;
drop table t_child_temp purge;
drop table t_child purge;
drop table t_parent purge;
