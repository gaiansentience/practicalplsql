--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427

select banner_full from v$version;

select * from user_objects;
select * from user_associations;

create type numbers_nt as table of number
/

create or replace function optimize_numbers_nt (
    p_collection in numbers_nt) return numbers_nt
is
begin
    return p_collection;
end optimize_numbers_nt;
/


create type numbers_nt_xstats_o as object (
    "_reserved" number,
    
    static function ODCIGetInterfaces (p_interfaces out sys.ODCIObjectList) return number,
    
    static function ODCIStatsTableFunction(
        p_function in sys.ODCIFuncInfo,
        p_stats out sys.ODCITabFuncStats,
        p_args in sys.ODCIArgDescList,
        p_collection in numbers_nt
        ) return number
    );
/

create type body numbers_nt_xstats_o as
    static function ODCIGetInterfaces(p_interfaces out sys.ODCIObjectList) return number
    is
    begin
        p_interfaces := sys.ODCIObjectList(sys.ODCIobject('SYS', 'ODCISTATS2'));
        return ODCIConst.success;
    end ODCIGetInterfaces;
    
    static function ODCIStatsTableFunction(
        p_function in sys.ODCIFuncInfo,
        p_stats out sys.ODCITabFuncStats,
        p_args in sys.ODCIArgDescList,
        p_collection in numbers_nt
    ) return number
    is
    begin
        p_stats := sys.ODCITabFuncStats(p_collection.count);
        return ODCIConst.success;
    end ODCIStatsTableFunction;

end;
/


associate statistics with functions optimize_numbers_nt using numbers_nt_xstats_o
/

disassociate statistics from functions optimize_numbers_nt
/


select column_value
from table(
    numbers_nt(1,2,3,4)
)
/


select column_value
from table(
optimize_numbers_nt(
    numbers_nt(1,2,3,4)
    )
)
/

