create or replace file format bookings_csv_format
    type = 'CSV'
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    NULL_IF = ('NULL','null','');

CREATE STAGE STG_ECOMMERCE
FILE_FORMAT = bookings_csv_format;

CREATE or replace table ECOM_Sales(
    date_of_sales string,
    total_revenue string
);

COPY INto ecom_sales
from @STG_ECOMMERCE
FILE_FORMAT = (FORMAT_NAME = bookings_csv_format)
ON_ERROR = 'CONTINUE'

SELECT * from ecom_sales

