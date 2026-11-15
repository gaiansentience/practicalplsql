select banner_full from v$version;

create usecase domain if not exists d_name as varchar2(50) not null
/


create table if not exists gardens(
id int primary key,
name d_name,
description varchar2(100)
)
/

create table if not exists attendants(
id int primary key,
name d_name
)
/


create table if not exists trees(
id int primary key,
common_name d_name,
leaf_morphology varchar2(20),
deciduous boolean
max_height number,
max_diameter number,
shade_factor number
)
/

create table if not exists tree_plantings(
id int primary key,
garden_id number references gardens(id),
tree_id references trees(id),
name d_name,
planted date,
height number,
diameter number,
measured date
)
/


create table if not exists ponds(
id int primary key,
garden_id number references gardens(id),
name d_name,
established date,
habitat varchar2(20),
water_depth number,
water_volume number,
flowing boolean
)
/

create table if not exists flowerbeds(
id int primary key,
garden_id number references gardens(id),
name d_name,
established date,
soil_type varchar2(20),
soil_depth number,
shade_factor number
)
/


create table if not exists fish(
id int primary key,
name d_name,
average_length number,
color varchar2(20),
habitat varchar2(20),
diet varchar2(20)
)
/

create table if not exists fish_placements(
id int primary key,
pond_id number references ponds(id),
fish_id references fish(id),
population number,
census date
)
/


create table if not exists flowers(
id int primary key,
name d_name,
petals varchar2(20),
color varchar2(20),
soil varchar2(20),
light_preference number
)
/

create table if not exists flower_plantings(
id int primary key,
flowerbed_id number references flowerbeds(id),
flower_id int references flowers(id),
introduced date
)
/

create table if not exists assignments(
garden_id number references gardens(id),
attendent_id number references attendants(id),
constraint assignments_pk primary key (garden_id, attendent_id)
)
/

--create types for each

--gardens contain ponds and flowerbeds and trees
--flowerbeds contain flowers
--ponds contain fish

--insert some of each


with my_trees as (

, my_fish as (

, my_flowers as (


), tree_json...
), fish_json...
), flower_json...
)
select
    (select collect as tree_type_nt from my_trees) as tree_collection,
    (select collect as fish_type_nt from my_fish) as fish_collection,
    (select collect as flower_type_nt from my_flowers) as flower_collection,
    ( select json_object('garden' values json_array(select tree_json, select fish_json, select flower_json)) ) as garden_plan_json
from dual
/

