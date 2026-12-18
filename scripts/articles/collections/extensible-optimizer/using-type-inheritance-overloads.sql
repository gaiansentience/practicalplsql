--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427

select banner_full from v$version;

select * from user_objects;
select * from user_associations;

create or replace type numbers_nt as table of number
/

create or replace type strings10_nt as table of varchar2(10 char)
/



create or replace type xstats_base as object (
    "_reserved" number,
    
    static function ODCIGetInterfaces (i out sys.ODCIObjectList) return number
            
    )
not final
not instantiable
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
        
    static function get(
        c in numbers_nt) return numbers_nt
        
)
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

    static function get(
        c in numbers_nt) return numbers_nt
    is
    begin
        return c;
    end get;

end;
/

create or replace type strings10_nt_xstats under xstats_base (

    static function ODCIStatsTableFunction(
        f in sys.ODCIFuncInfo,
        s out sys.ODCITabFuncStats,
        a in sys.ODCIArgDescList,
        c in strings10_nt
        ) return number,
        
    static function get(
        c in strings10_nt) return strings10_nt

)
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

    static function get(
        c in strings10_nt) return strings10_nt
    is
    begin
        return c;
    end get;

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
numbers_nt_xstats.get(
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
strings10_nt_xstats.get(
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

drop type numbers_nt
/

drop type strings10_nt
/
