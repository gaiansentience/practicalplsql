create or replace function strings10_nt_stats_function (
    c in strings10_nt
    ) return strings10_nt
is
begin
    return c;
end strings10_nt_stats_function;
/