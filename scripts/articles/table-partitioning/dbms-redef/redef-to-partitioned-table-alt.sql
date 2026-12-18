
exec dbms_session.set_identifier('einstein');

select dbms_session.get_identifier() from dual;

select sys_context('userenv','client_identifier')
from dual;

select userenv('sessionid')
from dual;


create table t_parent(
    id int,
    code varchar2(20),
    info varchar2(200),
    constraint t_parent_pk
        primary key (id, code)
)
/

begin

insert into t_parent (id, code, info)
select level as id, 'c'||level, 'info ' || level as info
from dual
connect by level < 100;

commit;
end;
/

--drop table t_child cascade constraints purge;
create table t_child(
    id int constraint t_child_pk primary key,
    parent_id int not null,
    parent_code varchar2(20) not null,
    code varchar2(20) not null,
    info varchar2(100),
    extra_col varchar2(40),
    a number not null,
    b number not null,
    c number,
    x varchar2(20) not null,
    y varchar2(30),
    z varchar2(20),
    constraint t_child_fk_t_parent
        foreign key (parent_id, parent_code) 
        references t_parent(id, code)
) 
nocompress noparallel
/

begin

--insert into t_parent (id, code, info)
--select level as id, 'c'||level, 'info ' || level as info
--from dual
--connect by level < 100;

insert into t_child (id, parent_id,parent_code, code, info, a, b, c, x, y, z)
select level as id, (mod(level,99)+1) as parent_id, 'c'||(mod(level,99)+1) as parent_code
,'cc'||mod(level,42) as code, 'info' || round(level/111,9) as info
, round(level / 3) as a, round(level/33,3) as b, round(level/333,5) as c
, 'xx'||mod(level,7) as x, 'yy' || mod(level,6) as y, 'zz' || mod(level,42) as z
from dual 
connect by level < 1000;

--insert into t_gchild(id, child_id, info)
--select level as id, mod(level,999)+1 as child_id, 'info' || level as info
--from dual 
--connect by level < 10000;

commit;

end;
/



create index t_child_g_ix_abc on t_child(a, b, c);
create index t_child_g_ix_code on t_child(code, x);
--to be local and compressed by parent_id, parent_code
create index t_child_l_ix_t_parent on t_child(parent_id, parent_code);
create index t_child_l_ix_parent_ab on t_child(parent_id, parent_code, a,b);
create index t_child_l_ix_parent_ba on t_child(parent_id, parent_code, b,a);
--obsolete indexes need to be combined as local
create index t_child_o_ix_parent_x on t_child(parent_id, parent_code, x);
create index t_child_o_ix_parent_y on t_child(parent_id, parent_code, y);


select compression, compress_for
from user_tables where table_name = 'T_CHILD';

alter table t_child move nocompress;

--unused columns?  dbms_redef should ignore? yes  or use redef to move the table first
alter table t_child set unused column extra_col;
alter table t_child drop unused columns checkpoint 100;


create table t_gchild(
    id int constraint t_gchild_pk primary key,
    child_id int constraint t_gchild_fk_t_child
    references t_child(id),
    info varchar2(20)
)
/

create index t_gchild_fk_t_child on t_gchild(child_id);

begin

insert into t_gchild(id, child_id, info)
select level as id, mod(level,999)+1 as child_id, 'info' || level as info
from dual 
connect by level < 10000;

commit;

end;
/

drop table t_child_temp cascade constraints purge;
drop materialized view t_child_temp;

create table t_child_temp(
    id int, --constraint t_child_pk primary key,
    parent_id int,-- not null,
    parent_code varchar2(20),-- not null,
    code varchar2(20),-- not null,
    info varchar2(100),
    a number,-- not null,
    b number,-- not null,
    c number,
    x varchar2(20),-- not null,
    y varchar2(30),
    z varchar2(20)
--    constraint t_child_fk_t_parent
--        foreign key (parent_id, parent_code) 
--        references t_parent(id, code)
) partition by hash(parent_id, parent_code)
partitions 4
nocompress noparallel
/

create unique index newt_child_g_pk on t_child_temp(id) global;
create index newt_child_g_ix_abc on t_child_temp(a, b, c) global;
create index newt_child_g_ix_code_x on t_child_temp(code, x) global;
--to be local and compressed by parent_id, parent_code
create index newt_child_l_ix_t_parent on t_child_temp(parent_id, parent_code) local;
create index newt_child_l_ix_parent_ab on t_child_temp(parent_id, parent_code, a,b) local compress 2;
create index newt_child_l_ix_parent_ba on t_child_temp(parent_id, parent_code, b,a) local compress 2;
--obsolete indexes need to be combined as local
create index t_child_o_ix_parent_xy on t_child_temp(parent_id, parent_code, x,y) local compress 2;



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

select * from user_tab_cols where table_name in ('T_CHILD', 'T_CHILD_TEMP') order by column_id;

select * from user_indexes
where table_name in ('T_CHILD', 'T_CHILD_TEMP');

select * from user_ind_columns where table_name in ('T_CHILD','T_CHILD_TEMP') order by index_name, column_position;

select * from user_tables;

select * from user_tab_partitions;
select * from user_ind_partitions;

select * from user_constraints
where table_name in ('T_CHILD','T_CHILD_TEMP','T_GCHILD')
order by table_name, constraint_name;

update t_child set info = initcap(info);
commit;

exec dbms_redefinition.sync_interim_table(user, 'T_CHILD', 'T_CHILD_TEMP');


-- rollback --tmp foreign keys pointing to table may not be removed
exec dbms_redefinition.rollback(user, 'T_CHILD', 'T_CHILD_TEMP');

-- finalize:  --t_gchild still has a foreign key pointing to temp child
exec dbms_redefinition.abort_rollback(user, 'T_CHILD', 'T_CHILD_TEMP');


drop table t_gchild purge;
drop table t_child_temp purge cascade constraints;
drop table t_child purge;
drop table t_parent purge;
