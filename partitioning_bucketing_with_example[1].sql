
CREATING NON PARTITION TABLE :
USE DATABASE PARTBUCK;

create table employee(id int,name string,sal int,gender string, dno int)
row format delimited
fields terminated by ',';


DATA FILE:
vi /home/itv020331/employee.txt
101	aaa	1000	m	11
102	bbb	2000	f	12
103	ccc	3000	m	12
104	ddd	4000	f	13
105	eee	5000	m	11

LOADING DATA:
HIVE> LOAD DATA INPATH '/user/itv020331/hive_data/employee.txt'
INTO TABLE employee;


STATIC PARTITION :

CREATING PARTITION TABLE:

create table emppart_static(id int,name string,sal int, dno int)
partitioned by (s string)
row format delimited
fields terminated by ',';


LOADING DATA TO PARTITION DATA BY SELECTING DATA FROM NON-PARTITION TABLE :

INSERT OVERWRITE TABLE emppart_static
PARTITION(s='f')
SELECT id, name, sal, dno 
FROM employee 
WHERE gender='f';

	 
insert overwrite table emppart_static
partition(gender='m')
select id,name,sal,dno from emp where gender='m';
or 
INSERT OVERWRITE TABLE emppart_static
PARTITION(s='m')
SELECT id, name, sal, dno 
FROM employee 
WHERE gender='m';



------------------------------------------------------------------------------------------------------------------------------------------------------
	 
	 

Dynamic Partitions:

before going with dynamic partition,we need to set the following property
hive>set hive.exec.dynamic.partition=true;

here we are enabling dynamic partition,default it is disabled
here except primary partition,all remaining partitions,we are making dynamic,
to make primary partition also dynamic,set the following property

hive>set hive.exec.dynamic.partition.mode=nonstrict;
by default it is strict


create table emppart_dynamic(id int,name string,sal int, dno int)
partitioned by (gender string)
row format delimited
fields terminated by ',';


insert overwrite table emppart_dynamic
select id,name,sal,dno,gender from emp;

TO SEE NO OF PARTITIONS ON TABLE;

show partitions emppart;

--------------------------------------------------------------------------------------------------------------------------------------------------


BUCKETING;


create table emp_buck(id int,name string,sal int,gender string, dno int)
clustered by (gender) into 2 buckets
row format delimited
fields terminated by ',';

-- Show the bucketed table structure
SHOW CREATE TABLE users_bucketed;

-- Load data into bucketed table
-- Note: For bucketing to work properly, set the following properties
SET hive.enforce.bucketing = true;
SET hive.exec.dynamic.partition = true;

insert overwrite table emp_buck select * from emp;



combine partitioning and bucketing 


create table emppart_buck (id int,name string,sal int, dno int)
partitioned by (gender string)
clustered by (sal) into 2 buckets
row format delimited
fields terminated by ',';



insert overwrite table emppart_buck
select id,name,sal,dno,gender from emp;



