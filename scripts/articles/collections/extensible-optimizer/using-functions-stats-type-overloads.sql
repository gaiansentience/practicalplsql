--based on Adrian Billington https://www.oracle-developer.net/display.php?id=427

select banner_full from v$version;

select * from user_objects where object_name like '%nt' or object_name like '%xstats%';
select * from user_associations;


create or replace function get_stats_numbers_nt (
    p_collection in numbers_nt) return numbers_nt
is
begin
    return p_collection;
end get_stats_numbers_nt;
/

create or replace function get_stats_strings10_nt (
    c in strings10_nt) return strings10_nt
is
begin
    return c;
end get_stats_strings10_nt;
/

--overload statsTableFunction for each type of collection
create or replace type xstats_o as object (
    "_reserved" number,
    
    static function ODCIGetInterfaces (p_interfaces out sys.ODCIObjectList) return number,
    
    static function ODCIStatsTableFunction(
        p_function in sys.ODCIFuncInfo,
        p_stats out sys.ODCITabFuncStats,
        p_args in sys.ODCIArgDescList,
        p_collection in numbers_nt
        ) return number,
        
    static function ODCIStatsTableFunction(
        p_function in sys.ODCIFuncInfo,
        p_stats out sys.ODCITabFuncStats,
        p_args in sys.ODCIArgDescList,
        p_collection in strings10_nt
        ) return number

    );
/

create or replace type body xstats_o as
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

    static function ODCIStatsTableFunction(
        p_function in sys.ODCIFuncInfo,
        p_stats out sys.ODCITabFuncStats,
        p_args in sys.ODCIArgDescList,
        p_collection in strings10_nt
    ) return number
    is
    begin
        p_stats := sys.ODCITabFuncStats(p_collection.count);
        return ODCIConst.success;
    end ODCIStatsTableFunction;

end;
/


associate statistics with functions get_stats_numbers_nt, get_stats_strings10_nt using xstats_o
/

associate statistics with functions get_stats_strings10_nt using xstats_o
/

associate statistics with functions get_stats_strings10_nt using xstats_o
/



select column_value
from table(
    numbers_nt(1,2,3,4)
)
/


select column_value
from table(
get_stats_numbers_nt(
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
        get_stats_numbers_nt(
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

--nice wrapper but only one function per package
select column_value
from table(
get_stats_strings10_nt(
    strings10_nt('1','2','3','4')
    )
)
/


disassociate statistics from functions get_stats_numbers_nt
/

disassociate statistics from functions get_stats_strings10_nt
/


drop function if exists get_stats_numbers_nt
/

drop function if exists get_stats_strings10_nt
/

drop type if exists xstats_o
/

drop type if exists numbers_nt
/

drop type if exists strings10_nt
/