create or replace package util_collection_stats as


function get(c in number_nt) return number;

function get(c in string10_nt) return number;

end util_collection_stats;
/

create or replace package body util_collection_stats as

    function get(c in number_nt) return number
    is
    begin
        return c;
    end get;
    
    function get(c in string10_nt) return number
    is
    begin
        return c;
    end get;

end util_collection_stats;
/

