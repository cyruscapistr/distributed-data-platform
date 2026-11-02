-- this script loads data into postgres db

COPY activities (actcode_code, actcode_text)
FROM '/data/tabl-0-list-of-activities.csv'
WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8');

COPY female_time_all (year, actcode_code, avg_hrs_per_day)
FROM '/data/table-1-time-spent-by-females-on-activities.csv'
WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8');

COPY male_time_all (year, actcode_code, avg_hrs_per_day)
FROM '/data/table-2-time-spent-by-males-on-activities.csv'
WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8');

COPY female_time_weekday (year, actcode_code, avg_hrs_per_day)
FROM '/data/table-3-time-spent-by-females-on-activities-on-weekdays.csv'
WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8');

COPY male_time_weekday (year, actcode_code, avg_hrs_per_day)
FROM '/data/table-4-time-spent-by-males-on-activities-on-weekdays.csv'
WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8');

COPY female_time_weekend (year, actcode_code, avg_hrs_per_day)
FROM '/data/table-5-time-spent-by-females-on-activities-on-weekends.csv'
WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8');

COPY male_time_weekend (year, actcode_code, avg_hrs_per_day)
FROM '/data/table-6-time-spent-by-males-on-activities-on-weekends.csv'
WITH (FORMAT csv, HEADER true, NULL '', ENCODING 'UTF8');