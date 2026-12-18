--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427

select banner_full from v$version;

select * from user_objects where object_name like '%NT' or object_name like '%XSTATS%';
select * from user_associations;

create or replace type numbers_nt as table of number
/

create or replace type strings10_nt as table of varchar2(10 char)
/


create or replace package util_xstats as

    function get(
        c in numbers_nt
    ) return numbers_nt;
    
    function get(
        c in strings10_nt
    ) return strings10_nt;
    
end util_xstats;
/
    
create or replace package body util_xstats as

    function get(
        c in numbers_nt
    ) return numbers_nt
    is
    begin
        return c;
    end get;

    function get(
        c in strings10_nt
    ) return strings10_nt
    is
    begin
        return c;
    end get;
    
end util_xstats;
/



create or replace type util_xstats_o as object (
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
        ) return number

    );
/

create or replace type body util_xstats_o as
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

end;
/


--package methods are overloaded and stats type ODCIStatsTableFunction is overloaded
associate statistics with packages util_xstats using util_xstats_o
/


select column_value
from table(
    numbers_nt(1,2,3,4)
)
/

select column_value
from table(
util_xstats.get(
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
        util_xstats.get(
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
util_xstats.get(
    strings10_nt('1','2','3','4')
    )
)
/



--cleanup

disassociate statistics from packages util_xstats;

drop package util_xstats;

drop type if exists UTIL_XSTATS_O
/

