declare
    function object_exists(n in varchar2, t in varchar2) return boolean
    is
        i number;
    begin
        select count(*) into i
        from user_objects
        where object_type = upper(t) and object_name = upper(n);
        return (i = 1);
    end object_exists;
    
    function association_exists(n in varchar2, t in varchar2) return boolean
    is
        i number := 0;
    begin
        if object_exists(n, t) then
            select count(*) into i
            from user_associations 
            where object_type = upper(t) and object_name = upper(n);
        end if;
        return (i = 1);
    end association_exists;
    
    procedure drop_association(n in varchar2, t in varchar2 default 'function')
    is
    begin
        if association_exists(n, t) then
            execute immediate 'disassociate statistics from ' || t || 's ' || n;
        end if;
    end drop_association;
begin

    drop_association('numbers_nt_stats_function');
    drop_association('strings10_nt_stats_function');
    drop_association('util_collection_stats', 'package');
    drop_association('collection_stats_object', 'type');
    
            
end;
/
        
    
        


disassociate statistics from types collection_stats_object
/


select * from user_associations;