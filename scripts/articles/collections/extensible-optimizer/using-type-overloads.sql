--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427

select banner_full from v$version;

select * from user_objects;
select * from user_associations;

create or replace type numbers_nt as table of number
/

create or replace type strings10_nt as table of varchar2(10 char)
/


create or replace type collection_stats_object as object (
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
        ) return number,
        
    static function get(
        c in numbers_nt) return numbers_nt,
        
    static function get(
        c in strings10_nt) return strings10_nt
        
    );
/

create or replace type body collection_stats_object as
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

    static function get(
        c in numbers_nt) return numbers_nt
    is
    begin
        return c;
    end get;

    static function get(
        c in strings10_nt) return strings10_nt
    is
    begin
        return c;
    end get;

end;
/


associate statistics with types collection_stats_object using collection_stats_object
/



select column_value
from table(
    numbers_nt(1,2,3,4)
)
/


select column_value
from table(
collection_stats_object.get(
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
        collection_stats_object.get(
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
collection_stats_object.get(
    strings10_nt('1','2','3','4')
    )
)
/



disassociate statistics from types collection_stats_object
/

drop type collection_stats_object
/

drop type numbers_nt
/

drop type strings10_nt
/
