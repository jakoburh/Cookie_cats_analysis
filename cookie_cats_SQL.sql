#statement is a line of code that does something and ends with ;
/*creating a new table:
CREATE TABLE table_id(
column_id_1  datatype constraint,
column_id_2 datatype constraint constrain,...
);
*/
#VARCHAR(length) is a short string, with a maximum length number of characters
#ctrl + 9 to select the connection
#if mysql server is not responding: Press Win + R, type services.msc, and press Enter. Find MySQL80 and activate it
#loading data
DROP DATABASE first_database; #deletes the database
CREATE SCHEMA first_database; #creates the database
USE first_database; #selects the first_base for further manipulation

-- Create a table for the Cookie Cats data- by creating the table beforehand I can define the datatypes
CREATE TABLE first_database.raw_data (
    userid INT,
    version VARCHAR(20),
    sum_gamerounds INT,
    retention_1 VARCHAR(5),
    retention_7 VARCHAR(5)
);

#how many rows and columnms does the data have?
--creating summary table
CREATE TABLE first_database.description_table (
    number_of_rows INT,
    number_of_columns INT
);  
-- Check how many rows are in data: 90 189 rows of data
SELECT COUNT(*) INTO @row_count FROM first_database.raw_data ; # * is for every row, INTO saves the value under different name=variable
-- update the summary table
INSERT INTO first_database.description_table(number_of_rows) VALUES (@row_count); #if there's already value in the column use UPDATE
SELECT number_of_rows FROM description_table; #selecting the updated column if the change applied
-- Check how many columns are in data: 
SHOW COLUMNS FROM first_database.raw_data; #to manually count the number of columns:5
UPDATE description_table SET number_of_columns = 5 WHERE number_of_rows IS NOT NULL; #WHERE is lika an if statement for tables, the previous statement only applies where this condition is true

#checking data format
-- are there any missing values in the columns?
SELECT * FROM first_database.raw_data
WHERE userid IS NULL
OR version IS NULL
OR sum_gamerounds  IS NULL
OR retention_1  IS NULL
OR retention_7  IS NULL;

SELECT *
FROM first_database.raw_data
WHERE TRIM(version) = '' #checks for empty strings,removes spaces at the beginning and end of text
OR TRIM(userid) = ''
OR TRIM(sum_gamerounds) = ''
OR TRIM(retention_1) = ''
OR TRIM(retention_7) = '';
-- does each userid only appear once?
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT userid) AS unique_userids 
FROM first_database.raw_data; #the unique_userids and total_rows are the same- no repeated userid
#as an additional exercise, i will artificially add a duplicated row in a temporary dataframe
CREATE TEMPORARY TABLE first_database.duplicate_practice AS SELECT * FROM first_database.raw_data ORDER BY userid LIMIT 5; #from all rows select top 5 ones based on lowest user ID

INSERT INTO first_database.duplicate_practice (userid, version, sum_gamerounds, retention_1, retention_7) SELECT userid, version, sum_gamerounds, retention_1, retention_7 FROM first_database.raw_data ORDER BY userid LIMIT 1; #duplicates the first row as the last entry
SELECT * FROM first_database.duplicate_practice; #check the updated table

SELECT COUNT(*) AS total_rows, COUNT(DISTINCT userid) AS unique_userids FROM first_database.duplicate_practice; #count the number of unique userid
SELECT userid, COUNT(*) AS frequency #@ is for variable, while AS is just a name for column
FROM first_database.duplicate_practice
GROUP BY userid #grouping similar to python pandas
HAVING COUNT(*) > 1; #grouping applies only to those rows that show up more than once

-- are there only TRUE and FALSE values in the columns retention_1 and retention_7?
SELECT DISTINCT retention_1 FROM first_database.raw_data;

SELECT DISTINCT retention_7 FROM first_database.raw_data;
-- are there only gate_30 and gate_40 in column version? How many entries belong to each group?
SELECT COUNT(*) AS total_rows, COUNT(DISTINCT version) AS unique_version FROM first_database.raw_data; #there are 2 unique versions with 90 189 entries

SELECT version, COUNT(*) as frequency
FROM first_database.raw_data
GROUP BY version;
#gate_30 has 44 700 entries while gate_40 has 45 489 entries. The difference is 789 entries
-- sum_gamerounds is the number of all round played by the user. Are there any negative values? If the value is 0 those entries should carefully considered
SELECT SUM(CASE WHEN sum_gamerounds < 0 THEN 1 ELSE 0 END) AS negative_round_rows FROM first_database.raw_data; #TRUE=1, FALSE=0, CASE means to apply the following condition on each row
#it returned 0- no negative values
SELECT SUM(CASE WHEN sum_gamerounds = 0 THEN 1 ELSE 0 END) AS zero_round_rows FROM first_database.raw_data; #END closes the CASE- it means the condition for that row ends there
#it returned 3 994 entries with 0 played rounds: they should be excluded when answering the question of which gate_location is prefered == 86 195

-- how many people stayed after 1 day with gate_30 and gate_40 compared to day 7?
CREATE TABLE first_database.relevant_entries AS SELECT * FROM first_database.raw_data WHERE sum_gamerounds > 0;
SELECT COUNT(*) from first_database.relevant_entries; #86 195 rows just as expected

CREATE TABLE first_database.player_retention (
test_version VARCHAR (7),
Day_1_percentage FLOAT,
Day_7_percentage FLOAT,
Difference FLOAT);

INSERT INTO first_database.player_retention (test_version, Day_1_percentage, Day_7_percentage, Difference) #creating entries for player_retention into those four columns
SELECT version, Day_1_percentage, Day_7_percentage, Day_7_percentage - Day_1_percentage #by selecting these values-v
FROM(SELECT version,
ROUND(100.0 * SUM(CASE WHEN retention_1 = 'TRUE' THEN 1 ELSE 0 END) / COUNT(*), 2) AS Day_1_percentage, #calculating percentage
ROUND(100.0 * SUM(CASE WHEN retention_7 = 'TRUE' THEN 1 ELSE 0 END) / COUNT(*), 2) AS Day_7_percentage
FROM first_database.relevant_entries GROUP BY version
) AS gate_rates;
/*the exact order SQL reads in:
1. Read relevant_entries and groups the according to version: gate_30 and gate_40
2. Inner SELECT calculates the percantage for both groups with it's WHEN condition and saves them as chosen column
3. The outer SELECTS picks the version from the grouped relevant_entries, adds the calculated percentages and calculates the difference between them
4. INSERT INTO takes outer selected values and brings them into table player_retention
*/
SELECT * FROM first_database.player_retention;
TRUNCATE TABLE first_database.player_retention; #clearing table's rows- while I'm learning what the code does

#the day_1 and day_7 percentages for both gates are very similar, the difference of differences is only 0.28
#the main problem with this data is that we do not know if players actually even made it to level 30 or level 40, we just know how many rounds they played and if they played it after a certain amount of days
#so based on flawed methodology of data aquisition i wouldn't confidently draw any conclusions
#based on this data gate_30 had more players playing after one day of installing (46.75%) and seven days (19.84%) compared to gate_40 46.22% and 19.03%

#_________________________________________________________________________________________________________________________________________________________________________
-- calculate min, max, mean, median values of game rounds for players who played it for less than 1 days, less than 7 days and 7 or more days
CREATE TABLE first_database.rounds_statistics (
time_played VARCHAR (40),
number_of_players INT,
min_rounds INT,
max_rounds INT,
average_rounds FLOAT,
median_rounds FLOAT,
Q1 FLOAT,
Q3 FLOAT,
IQR FLOAT
);
#only those who didnt play on day 1 and day 7
CREATE TEMPORARY TABLE first_database.selected_rows AS SELECT * FROM first_database.raw_data WHERE retention_1 = "False" AND retention_7 = "False"; #WHEN is like an IF statement in python, WHERE is like Boolean mask in pandas: raw_data[raw_data["sum_gamerounds"] > 0]
SELECT * FROM first_database.selected_rows;
SELECT COUNT(*) FROM first_database.selected_rows; #there are 46 437 rows

INSERT INTO first_database.rounds_statistics (time_played,number_of_players,min_rounds,max_rounds,average_rounds,median_rounds,Q1,Q3,IQR)
SELECT time_played, number_of_players, min_rounds, max_rounds, average_rounds, median_rounds, Q1, Q3, Q3-Q1
FROM(SELECT "Missed days 1 and 7" AS time_played, COUNT(*) AS number_of_players, MIN(sum_gamerounds) AS min_rounds, MAX(sum_gamerounds) AS max_rounds, AVG(sum_gamerounds) AS average_rounds, 
AVG(CASE WHEN round_position = 23219 THEN sum_gamerounds END) AS median_rounds,
AVG(CASE WHEN round_position IN (11609, 11610) THEN sum_gamerounds END) AS Q1,
AVG(CASE WHEN round_position IN (34828, 34829) THEN sum_gamerounds END) AS Q3 
FROM (SELECT sum_gamerounds,
ROW_NUMBER() OVER (ORDER BY sum_gamerounds) AS round_position FROM first_database.selected_rows #it gives index number, with the lowest round getting 1 and the following 2 and so on => indexing based on rounds
) AS numbered_rows
) AS calculated_row;
SELECT * FROM first_database.rounds_statistics;
DROP TEMPORARY TABLE IF EXISTS first_database.selected_rows;
#for those who played on day 7, more general
CREATE TEMPORARY TABLE first_database.selected_rows AS SELECT * FROM first_database.raw_data WHERE retention_1 = "True" AND retention_7 = "False";

INSERT INTO first_database.rounds_statistics (time_played, number_of_players, min_rounds, max_rounds, average_rounds, median_rounds, Q1, Q3, IQR)
SELECT "Played day 1 and missed day 7", number_of_players, min_rounds, max_rounds, average_rounds, median_rounds, Q1,Q3, Q3 - Q1
FROM (SELECT COUNT(*) AS number_of_players, MIN(sum_gamerounds) AS min_rounds, MAX(sum_gamerounds) AS max_rounds,AVG(sum_gamerounds) AS average_rounds,
AVG(CASE WHEN round_position IN ((total_rows + 1) DIV 2, (total_rows + 2) DIV 2)THEN sum_gamerounds END) AS median_rounds,
AVG(CASE WHEN round_position IN ((half_rows + 1) DIV 2,(half_rows + 2) DIV 2)THEN sum_gamerounds END) AS Q1,
AVG(CASE WHEN (total_rows - round_position + 1) IN ((half_rows + 1) DIV 2,(half_rows + 2) DIV 2) THEN sum_gamerounds END) AS Q3
FROM (SELECT sum_gamerounds, ROW_NUMBER() OVER (ORDER BY sum_gamerounds) AS round_position,
COUNT(*) OVER () AS total_rows, COUNT(*) OVER () DIV 2 AS half_rows FROM first_database.selected_rows) AS numbered_rows
) AS calculated_row;

SELECT * FROM first_database.rounds_statistics;
DROP TEMPORARY TABLE IF EXISTS first_database.selected_rows;

#for those who played on day 1 and 7
CREATE TEMPORARY TABLE first_database.selected_rows AS SELECT * FROM first_database.raw_data WHERE retention_1 = "True" AND retention_7 = "True";

INSERT INTO first_database.rounds_statistics (time_played, number_of_players, min_rounds, max_rounds, average_rounds, median_rounds, Q1, Q3, IQR)
SELECT "Played on days 1 and 7", number_of_players, min_rounds, max_rounds, average_rounds, median_rounds, Q1,Q3, Q3 - Q1
FROM (SELECT COUNT(*) AS number_of_players, MIN(sum_gamerounds) AS min_rounds, MAX(sum_gamerounds) AS max_rounds,AVG(sum_gamerounds) AS average_rounds,
AVG(CASE WHEN round_position IN ((total_rows + 1) DIV 2, (total_rows + 2) DIV 2)THEN sum_gamerounds END) AS median_rounds,
AVG(CASE WHEN round_position IN ((half_rows + 1) DIV 2,(half_rows + 2) DIV 2)THEN sum_gamerounds END) AS Q1,
AVG(CASE WHEN (total_rows - round_position + 1) IN ((half_rows + 1) DIV 2,(half_rows + 2) DIV 2) THEN sum_gamerounds END) AS Q3
FROM (SELECT sum_gamerounds, ROW_NUMBER() OVER (ORDER BY sum_gamerounds) AS round_position,
COUNT(*) OVER () AS total_rows, COUNT(*) OVER () DIV 2 AS half_rows FROM first_database.selected_rows) AS numbered_rows
) AS calculated_row;

SELECT * FROM first_database.rounds_statistics;
DROP TEMPORARY TABLE IF EXISTS first_database.selected_rows;
#for those who played on day 7
CREATE TEMPORARY TABLE first_database.selected_rows AS SELECT * FROM first_database.raw_data WHERE retention_1 = "False" AND retention_7 = "True";

INSERT INTO first_database.rounds_statistics (time_played, number_of_players, min_rounds, max_rounds, average_rounds, median_rounds, Q1, Q3, IQR)
SELECT "Missed day 1 and played day 7", number_of_players, min_rounds, max_rounds, average_rounds, median_rounds, Q1,Q3, Q3 - Q1
FROM (SELECT COUNT(*) AS number_of_players, MIN(sum_gamerounds) AS min_rounds, MAX(sum_gamerounds) AS max_rounds,AVG(sum_gamerounds) AS average_rounds,
AVG(CASE WHEN round_position IN ((total_rows + 1) DIV 2, (total_rows + 2) DIV 2)THEN sum_gamerounds END) AS median_rounds,
AVG(CASE WHEN round_position IN ((half_rows + 1) DIV 2,(half_rows + 2) DIV 2)THEN sum_gamerounds END) AS Q1,
AVG(CASE WHEN (total_rows - round_position + 1) IN ((half_rows + 1) DIV 2,(half_rows + 2) DIV 2) THEN sum_gamerounds END) AS Q3
FROM (SELECT sum_gamerounds, ROW_NUMBER() OVER (ORDER BY sum_gamerounds) AS round_position,
COUNT(*) OVER () AS total_rows, COUNT(*) OVER () DIV 2 AS half_rows FROM first_database.selected_rows) AS numbered_rows
) AS calculated_row;

SELECT * FROM first_database.rounds_statistics;
DROP TEMPORARY TABLE IF EXISTS first_database.selected_rows;

SELECT SUM(number_of_players) AS sum_of_players from first_database.rounds_statistics; # returns 90 189 which is the same as the number of all players
#_____________________________________________________________________________________________________________________________________________________________________
-- I want to do calculate same statistics but by groups of version (gate_30, gate_40) without repeating the previous chunks of code
#because i could just add another column version, add AND version="gate_30" into the temporary table
#instead ill use partition by= divides data into compartments/groups without consolidating them like group by
CREATE TABLE first_database.rounds_statistics_by_version (
version VARCHAR (7),
time_played VARCHAR (40),
number_of_players INT,
min_rounds INT,
max_rounds INT,
average_rounds FLOAT,
median_rounds FLOAT,
Q1 FLOAT,
Q3 FLOAT,
IQR FLOAT
);

CREATE TABLE first_database.modified_data AS SELECT * FROM first_database.raw_data;#i dont want to modify original data
ALTER TABLE first_database.modified_data ADD COLUMN retention_group VARCHAR(20); #adding column
SELECT * FROM first_database.modified_data;
UPDATE first_database.modified_data SET retention_group= CASE
WHEN (retention_1 = "False" AND retention_7 = "False") THEN "Neither day"
WHEN (retention_1 = "True" AND retention_7 = "True") THEN "Both days"
WHEN (retention_1 = "True" AND retention_7 = "False") THEN "Day 1"
WHEN (retention_1 = "False" AND retention_7 = "True") THEN "Day 7"
ELSE "Other"
END;
SELECT * FROM first_database.modified_data;
SELECT retention_group, COUNT(*) AS number_of_players FROM first_database.modified_data GROUP BY retention_group; #checking how many players are in each retention_group

DROP TEMPORARY TABLE IF EXISTS first_database.partitioned_table;
#the data is seperate into gate_30 and gate_40 <nd further into retention_group. Each round_position starts at 1 with both versions
CREATE TEMPORARY TABLE first_database.partitioned_table AS SELECT *, ROW_NUMBER() OVER (PARTITION BY version,retention_group ORDER BY sum_gamerounds) AS round_position,COUNT(*) OVER (PARTITION BY version,retention_group) AS players_per_group FROM first_database.modified_data; #ROW_NUMBER() gives index OVER () tells it how it should index; OVER (ORDER BY sum_gamerounds)=the lowest round gets index 1
#, in the *, seperates expressions in the SELECT CLAUSE: not just selecting all columns (*) but also partitioned columns
SELECT * FROM first_database.partitioned_table;

#using groupby to calculate count, min, max, mean- all the partitions will collapse into one row with group by function
INSERT INTO first_database.rounds_statistics_by_version (version,time_played,number_of_players,min_rounds,max_rounds,average_rounds, median_rounds, Q1, Q3, IQR)
SELECT *, Q3 - Q1 AS IQR FROM ( #to calculate IQR from the following defined Q1 and Q3; SQL doesn't allow usage of defined Q1 and Q3 in same query
SELECT version, retention_group, COUNT(*) AS number_of_players, MIN(sum_gamerounds) AS min_rounds, MAX(sum_gamerounds) AS max_rounds, AVG(sum_gamerounds) as average_rounds, 
AVG(CASE WHEN round_position IN ((players_per_group + 1) DIV 2, (players_per_group + 2) DIV 2)THEN sum_gamerounds END) AS median_rounds,
AVG(CASE WHEN round_position IN (((players_per_group DIV 2) + 1) DIV 2,((players_per_group DIV 2) + 2) DIV 2)THEN sum_gamerounds END)AS Q1,
AVG(CASE WHEN (players_per_group - round_position + 1) IN (((players_per_group DIV 2) + 1) DIV 2,((players_per_group DIV 2) + 2) DIV 2) THEN sum_gamerounds END) AS Q3 # we reverse the row counting
FROM first_database.partitioned_table GROUP BY version, retention_group) 
AS calculated_rows;
#DIV is integer devision- it divides with selected number (2) and ignores the decimal part of the reult of division; 1.9 -> 1, 2.297 -> 2
#in this pipeline we use median-of-halves exclusion method!!!
SELECT * FROM first_database.rounds_statistics_by_version;

