--Run as sys
prompt rquired grants for running display_cursor or autotrace

grant select on sys.v_$session to practicalplsql;
grant select on sys.v_$sql_plan to practicalplsql;
grant select on sys.v_$sql to practicalplsql;
grant select on sys.v_$sesstat to practicalplsql;
grant select on sys.v_$statname to practicalplsql;
grant select on sys.v_$sql_plan_statistics_all to practicalplsql;
