--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427

select banner_full from v$version;

select * from user_objects;
select * from user_associations;

create type numbers_nt as table of number
/

create type strings10_nt as table of varchar2(10 char)
/

create table million_rows as
with nbase as (
select level as n
connect by level < 1000
), mbase as (
select
a.n as x, b.n as y
from nbase a
cross join nbase b
order by x, y
)
select rownum as id, x, y
from mbase
/

alter table million_rows add constraint million_rows_pk primary key (id)
/


create or replace type xstats_base as object (
    "_reserved" number,
    
    static function ODCIGetInterfaces (i out sys.ODCIObjectList) return number
            
    )
not final;
/

create or replace type body xstats_base as

    static function ODCIGetInterfaces(i out sys.ODCIObjectList) return number
    is
    begin
        i := sys.ODCIObjectList(sys.ODCIobject('SYS', 'ODCISTATS2'));
        return ODCIConst.success;
    end ODCIGetInterfaces;
    
end;
/

create or replace type numbers_nt_xstats under xstats_base (
    
    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in numbers_nt
        ) return number,
        
    static function get_stats(
        c in numbers_nt) return numbers_nt
        
    );
/

create or replace type body numbers_nt_xstats as
    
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

    static function get_stats(
        c in numbers_nt) return numbers_nt
    is
    begin
        return c;
    end get_stats;

end;
/

create or replace type strings10_nt_xstats under xstats_base (

    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in strings10_nt
        ) return number,
        
    static function get_stats(
        c in strings10_nt) return strings10_nt

    );
/

create or replace type body strings10_nt_xstats as
    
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

    static function get_stats(
        c in strings10_nt) return strings10_nt
    is
    begin
        return c;
    end get_stats;

end;
/




associate statistics with types numbers_nt_xstats using numbers_nt_xstats
/

associate statistics with types strings10_nt_xstats using strings10_nt_xstats
/


select column_value
from table(
    numbers_nt(1,2,3,4)
)
/


select column_value
from table(
numbers_nt_xstats.get_stats(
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

select *
from million_rows
where id in (
    select column_value 
    from table(
        numbers_nt_xstats.get_stats(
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
strings10_nt_xstats.get_stats(
    strings10_nt('1','2','3','4')
    )
)
/



disassociate statistics from types numbers_nt_xstats
/

disassociate statistics from types strings10_nt_xstats
/


drop type numbers_nt_xstats
/

drop type strings10_nt_xstats
/

drop type xstats_base
/

drop table million_rows purge
/