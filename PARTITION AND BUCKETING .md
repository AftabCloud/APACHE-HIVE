We’ll cover: partition and bucketing = using the hashing algorithm

✅ Creating database
✅ Creating source .txt files (with sample data)
✅ Loading into Hive (non-partition, static partition, dynamic partition, bucketing, partition+bucket)
✅ Checking folders & files in HDFS
________________________________________
🚀 Step 1: Create Database
-- Open Hive CLI in iTVersity lab
hive;

-- Create a database
create database aftab_db;

-- Switch to it
use aftab_db;
________________________________________
🚀 Step 2: Prepare Input Data Files
👉 In iTVersity labs, files should be placed in local path /home/itversity/ or uploaded to HDFS /user/itversity/.
Create these small files using vi editor:
File 1 → emp1.txt
101,aaa,1000,m,11
102,bbb,2000,f,12
103,ccc,3000,m,12
104,ddd,4000,f,13
105,eee,5000,m,11
 Check the ex 1 as 
ls -l emp1.txt
cat emp1.txt
hdfs dfs -mkdir -p /user/itv020331/aftab/input
hdfs dfs -put emp1.txt /user/itv020331/aftab/input/
hdfs dfs -ls /user/itv020331/aftab/input


File 2 → emp2.txt
201,alex,2500,m,21
202,sara,2600,f,22
203,john,2700,m,23
204,lisa,2800,f,24
205,mark,2900,m,25
File 3 → emp3.txt
301,ram,3000,m,31
302,sita,3100,f,32
303,krish,3200,m,33
304,geeta,3300,f,34
305,vijay,3400,m,35
👉 Copy files to HDFS:
hdfs dfs -mkdir -p /user/itv020331/aftab/input
hdfs dfs -put emp1.txt /user/itversity/aftab/input/
hdfs dfs -put emp2.txt /user/itversity/aftab/input/
hdfs dfs -put emp3.txt /user/itversity/aftab/input/
________________________________________
🚀 Step 3: Non-Partition Table
create table emp_nonpart1(id int, name string, sal int, gender string, dno int)
row format delimited
fields terminated by ',';

LOAD DATA INPATH '/user/itv020331/aftab/input/emp1.txt'
INTO TABLE emp_nonpart1;
select * from emp_nonpart1;

👉 Check HDFS folder:
hdfs dfs -ls /apps/hive/warehouse/aftab_db.db/emp_nonpart1
________________________________________
🚀 Step 4: Static Partition Table
create table emp_static1(id int, name string, sal int, dno int)
partitioned by (gender string)
row format delimited
fields terminated by ',';

insert overwrite table emp_static1
partition(gender='m')
select id,name,sal,dno from emp_nonpart1 where gender='m';

insert overwrite table emp_static1
partition(gender='f')
select id,name,sal,dno from emp_nonpart1 where gender='f';
👉 Check partitions:
show partitions emp_static1;





👉 Check HDFS:
hdfs dfs -ls /user/itv020331/mytables/aftab_db.db/emp_nonpart1 
hdfs dfs -ls /user/itv020331/mytables/aftab_db.db/emp_static1/gender=m
hdfs dfs -ls /user/itv020331/mytables/aftab_db.db/emp_static1/gender=f
Perfect! ✅ You now have partition folders with files inside:
 /user/itv020331/mytables/aftab_db.db/emp_static1/gender=m/000000_0
/user/itv020331/mytables/aftab_db.db/emp_static1/gender=f/000000_0
To see the content of these files, use:
# For male partition
hdfs dfs -cat/user/itv020331/mytables/aftab_db.db/emp_static1/gender=m/000000_0

# For female partition
hdfs dfs -cat /user/itv020331/mytables/aftab_db.db/emp_static1/gender=f/000000_0
________________________________________
🚀 Step 5: Dynamic Partition Table
set hive.exec.dynamic.partition=true;
set hive.exec.dynamic.partition.mode=nonstrict;

create table emp_dynamic1(id int,name string,sal int,dno int)
partitioned by (gender string)
row format delimited
fields terminated by ',';

insert overwrite table emp_dynamic1
select id,name,sal,dno,gender from emp_nonpart1;

show partitions emp_dynamic1;
👉 Check HDFS:
hdfs dfs -ls /user/itv020331/mytables/aftab_db.db/emp_dynamic1
________________________________________
🚀 Step 6: Bucketing Table
IN HIVE
set hive.enforce.bucketing = true;

IN THE ITLAB
create table emp_bucket1(id int,name string,sal int,gender string,dno int)
clustered by (gender) into 2 buckets
row format delimited
fields terminated by ',';

insert overwrite table emp_bucket1 select * from emp_nonpart1;
OR 
CREATE TABLE emp_bucket1(id INT, name STRING, sal INT, gender STRING, dno INT)
CLUSTERED BY (gender) INTO 2 BUCKETS
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
LOCATION '/user/itv020331/mytables/aftab_db.db/emp_bucket1';
INSERT OVERWRITE TABLE emp_bucket1
SELECT id, name, sal, gender, dno FROM emp_nonpart1;


👉 Check files in HDFS:
hdfs dfs -ls /apps/hive/ mytables /aftab_db.db/emp_bucket1
(You will see 2 files → bucket_00000, bucket_00001)
________________________________________
🚀 Step 7: Partition + Bucketing Table
create table emp_partbuck1( id int, name string, sal int, dno int )
partitioned by (gender string)
clustered by (sal) into 2 buckets
row format delimited
fields terminated by ',';

insert overwrite table emp_partbuck1
select id,name,sal,dno,gender from emp_nonpart1;

show partitions emp_partbuck1;
👉 Check HDFS:
hdfs dfs -ls /apps/hive/ mytables /aftab_db.db/emp_partbuck1
hdfs dfs -ls /apps/hive/ mytables /aftab_db.db/emp_partbuck1/gender=m
________________________________________
✅ This gives you 1 database → 3 input files → 5 tables (non-part, static, dynamic, bucket, part+bucket)
✅ You can repeat the same process with emp2.txt and emp3.txt for practice.



	






NEW FILE FOR PRACTICE 1000 ROWS:
HIVE > Use aftab.db;
[ITV] = hdfs dfs -mkdir -p /user/itv020331/aftab/input
hdfs dfs -put -f india_population_data.csv /user/itv020331/aftab/input/
# Verify
hdfs dfs -ls /user/itv020331/aftab/input
ls -l
ls -l *.csv
pwd.

🚀 Step 3: Non-Partition Table
drop table if exists india_nonpart;

create table india_nonpart(state string, city string, population bigint, year int, area_sq_km bigint, density int, region string)
row format delimited
fields terminated by ',';


tblproperties("skip.header.line.count"="1");   -- skip header
👉 This will succeed, because Hive will now create your table inside:

/user/itv020331/mytables/india_db.db/india_nonpart

LOAD DATA INPATH '/user/itv020331/aftab/input/india_population_data.csv'
INTO TABLE india_nonpart;

-- Check
select * from india_nonpart limit 10;

🚀 Step 4: Static Partition Table (partition by region)
sql
Copy
Edit
drop table if exists india_static;

create table india_static(
  state string,
  city string,
  population bigint,
  year int,
  area_sq_km bigint,
  density int
)
partitioned by (region string)
row format delimited
fields terminated by ',';

-- Example: Insert for one region (say North)
insert overwrite table india_static partition(region='North')
select state, city, population, year, area_sq_km, density
from india_nonpart where region='North';

-- Repeat for other regions
insert overwrite table india_static partition(region='South')
select state, city, population, year, area_sq_km, density
from india_nonpart where region='South';

-- Verify
show partitions india_static;


🚀 Step 5: Dynamic Partition Table (partition by region automatically)
sql
Copy
Edit
set hive.exec.dynamic.partition=true;
set hive.exec.dynamic.partition.mode=nonstrict;

drop table if exists india_dynamic;

create table india_dynamic(
  state string,
  city string,
  population bigint,
  year int,
  area_sq_km bigint,
  density int
)
partitioned by (region string)
row format delimited
fields terminated by ',';

insert overwrite table india_dynamic
select state, city, population, year, area_sq_km, density, region
from india_nonpart;




show partitions india_dynamic;

🚀 Step 6: Bucketing Table (bucket by state into 4 buckets)
sql
Copy
Edit
set hive.enforce.bucketing = true;

drop table if exists india_bucket;

create table india_bucket(
  state string,
  city string,
  population bigint,
  year int,
  area_sq_km bigint,
  density int,
  region string
)
clustered by (state) into 4 buckets
row format delimited
fields terminated by ',';

insert overwrite table india_bucket
select * from india_nonpart;

-- Check bucket files
!hdfs dfs -ls /user/itv020331/mytables/india_db.db/india_bucket
🚀 Step 7: Partition + Bucketing (partition by region, bucket by year)
sql
Copy
Edit
set hive.exec.dynamic.partition=true;
set hive.exec.dynamic.partition.mode=nonstrict;
set hive.enforce.bucketing = true;

drop table if exists india_partbuck;

create table india_partbuck(
  state string,
  city string,
  population bigint,
  year int,
  area_sq_km bigint,
  density int
)
partitioned by (region string)
clustered by (year) into 4 buckets
row format delimited
fields terminated by ',';

insert overwrite table india_partbuck
select state, city, population, year, area_sq_km, density, region
from india_nonpart;

show partitions india_partbuck;

-- HDFS check
!hdfs dfs -ls /user/itv020331/mytables/india_db.db/india_partbuck
✅ Now you’ll have:

india_nonpart → raw table (no partitions/buckets)

india_static → manually partitioned by region

india_dynamic → automatically partitioned by region

india_bucket → bucketed into 4 files by state

india_partbuck → partitioned by region, bucketed by year




 home itv]hadoop fs ls <location> location Check
hadoop fs cat <location> data check 