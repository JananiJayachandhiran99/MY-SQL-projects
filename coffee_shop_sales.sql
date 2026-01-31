CREATE DATABASE COFFEE_SHOP_SALES_DB;
USE COFFEE_SHOP_SALES_DB;
select * from coffee_shop_sales;
select count(*) from coffee_shop_sales;
UPDATE COFFEE_SHOP_SALES SET transaction_date = STR_TO_DATE(transaction_date, '%d-%m-%Y'); -- here we are changing the column transaction_date which is in "text" format, 
                            -- so we are changing all the values to string format, in which the data has year value '2023' 4 digit so we need to mention '%Y' not '%y' which is for 2 digit year '23'.
DESCRIBE coffee_shop_sales;
ALTER TABLE coffee_shop_sales MODIFY COLUMN transaction_date DATE;

UPDATE COFFEE_SHOP_SALES SET TRANSACTION_TIME = STR_TO_DATE(TRANSACTION_TIME, '%H:%i:%s');
ALTER TABLE COFFEE_SHOP_SALES MODIFY COLUMN TRANSACTION_TIME TIME;
ALTER TABLE COFFEE_SHOP_SALES CHANGE COLUMN ï»¿transaction_id transaction_id INT; -- the 'chage column' syntax rename the column as well as force the column to get under the mentioned data type.

   -- 1st KPI - Total sales for respective month -- 
SELECT ROUND(SUM(transaction_qty * unit_price),0) AS TOTAL_SALES FROM coffee_shop_sales WHERE MONTH(transaction_date) = 1; -- Getting sales for particular month from transaction_date field. The round function is to round the decimal value. 

   -- 2nd KPI - Month on month increase / decrease in sales --
SELECT MONTH(transaction_date) AS MONTH, ROUND(SUM(transaction_qty * unit_price),1), 
          (SUM(unit_price * transaction_qty) - LAG(SUM(unit_price * transaction_qty), 1)
    OVER (ORDER BY MONTH(transaction_date))) / LAG(SUM(unit_price * transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
    from coffee_shop_sales 
    WHERE MONTH(transaction_date) IN (4,5)
    GROUP BY MONTH(transaction_date)
    ORDER BY MONTH(transaction_date);
    
	-- 3rd KPI - Sales between selected month and previous month --
SELECT SUM(unit_price * transaction_qty) - LAG(SUM(unit_price * transaction_qty), 1)
    OVER (ORDER BY MONTH(transaction_date)) AS Sale_Diff from coffee_shop_sales where MONTH(transaction_date) IN (3,4,5) group by MONTH(transaction_date) ; 
    
    -- 4th KPI - Total no.of orders from each respt month --
SELECT COUNT(transaction_id) AS TOTAL_ORDERS FROM coffee_shop_sales WHERE MONTH(transaction_date) = 5; -- FOR MAY MONTH
SELECT COUNT(transaction_id) AS TOTAL_ORDERS FROM coffee_shop_sales WHERE MONTH(transaction_date) = 3; -- FOR MAY MONTH 

    -- 5TH KPI - Month on month increase / decrease in no.of. orders --
SELECT MONTH(transaction_date), COUNT(transaction_id) AS TOTAL_ORDERS, 
          (COUNT(unit_price * transaction_qty) - LAG(COUNT(unit_price * transaction_qty), 1)
    OVER (ORDER BY MONTH(transaction_date))) / LAG(COUNT(unit_price * transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
    FROM coffee_shop_sales
    WHERE MONTH(transaction_date) IN (4,5)
    GROUP BY MONTH(transaction_date)
    ORDER BY MONTH(transaction_date); 
    
    -- 6TH KPI - DIFF in no.of.orders bet current month and previous month --
SELECT COUNT(transaction_id) - LAG(COUNT(transaction_id),1) OVER ( ORDER BY MONTH(transaction_date)) AS order_differences 
FROM coffee_shop_sales WHERE MONTH(transaction_date) IN (4,5) GROUP BY MONTH(transaction_date); 

    -- 7th KPI - Total quantity sold for each resp month --
SELECT SUM(transaction_qty) AS TOTAL_QUANTITY FROM coffee_shop_sales WHERE MONTH(transaction_date) = 5;

    -- 8TH KPI - Month on month increase / decrease in total quantity --
SELECT MONTH(transaction_date), SUM(transaction_qty) AS TOTAL_QUANTITY, 
          (SUM(transaction_qty) - LAG(SUM(transaction_qty), 1)
    OVER (ORDER BY MONTH(transaction_date))) / LAG(SUM(transaction_qty), 1) 
    OVER (ORDER BY MONTH(transaction_date)) * 100 AS mom_increase_percentage
    FROM coffee_shop_sales
    WHERE MONTH(transaction_date) IN (4,5)
    GROUP BY MONTH(transaction_date)
    ORDER BY MONTH(transaction_date); 
    
    -- 9th KPI - DIFF in total quantity bet current month and previous month --
SELECT SUM(transaction_qty) - LAG(SUM(transaction_qty),1) OVER (ORDER BY MONTH(transaction_date)) AS ORDER_DIFFERENCES
   FROM coffee_shop_sales WHERE MONTH(transaction_date) IN (4,5) GROUP BY MONTH(transaction_date);
   
   -- Chart requirement -- 
   -- Total sales, Total quantity, Total orders in particular day of a month -- 
SELECT SUM(transaction_qty * unit_price) AS TOTAL_SALES, COUNT(transaction_id) AS TOTAL_ORDERS, SUM(transaction_qty) AS TOTAL_QUANTITY 
   FROM coffee_shop_sales WHERE transaction_date = '2023-05-18';
   
SELECT CONCAT(ROUND((SUM(transaction_qty * unit_price))/1000, 1), 'K') AS TOTAL_SALES, 
       CONCAT(ROUND(COUNT(transaction_id)/1000, 1), 'K') AS TOTAL_ORDERS, 
       CONCAT(ROUND(SUM(transaction_qty)/1000, 1), 'K') AS TOTAL_QUANTITY 
   FROM coffee_shop_sales WHERE transaction_date = '2023-05-18';
   
   -- Sales pattern between weekdays and weekends -- 
   -- The SQL treats sunday - 1, monday - 2, .... sat - 7. --
SELECT  
   CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'WEEKENDS'
   ELSE 'WEEKDAYS'
   END AS DAY_TYPE,
   CONCAT(ROUND(SUM(transaction_qty * unit_price)/1000,1),'K') AS TOTAL_SALES
   FROM coffee_shop_sales 
   WHERE MONTH(transaction_date) = 5
   GROUP BY CASE WHEN DAYOFWEEK(transaction_date) IN (1,7) THEN 'WEEKENDS'  -- GROUP BY is used when there is aggregated funct used wrt any measure value, then that measure shd be used to group.
   ELSE 'WEEKDAYS'
   END; 
   
    -- Sales data by diff store location -- 
SELECT store_location,  CONCAT(ROUND(SUM(transaction_qty * unit_price)/1000,1),'K') AS TOTAL_SALES
FROM coffee_shop_sales
WHERE MONTH(transaction_date) = 5
GROUP BY store_location
ORDER BY TOTAL_SALES DESC;

   -- Average daily sales -- 
SELECT
 CONCAT(ROUND(AVG(TOTAL_SALES)/1000,1), 'K') AS AVG_SALES
  FROM
   (
   SELECT SUM(transaction_qty * unit_price) AS TOTAL_SALES
   FROM coffee_shop_sales
   WHERE MONTH(transaction_date) = 5
   GROUP BY transaction_date
   ) AS INTERNAL_QUERY;                       -- WE are taking the average from the internal query otherwise it will give wrong value.   

    -- Getting daily sales --
SELECT DAY(transaction_date) AS DAYS_OF_MONTH,
    SUM(transaction_qty * unit_price) AS TOTAL_SALES
    FROM coffee_shop_sales
   WHERE MONTH(transaction_date) = 5
   GROUP BY DAY(transaction_date)
   ORDER BY DAY(transaction_date);
   
    -- So now comparing the average sales finded above with the daily sales and seeing whether it is above average sale or below average sale --
    
SELECT DAYS_OF_MONTH,
  CASE WHEN TOTAL_SALES > AVG_SALES THEN "ABOVE AVERAGE"
       WHEN TOTAL_SALES < AVG_SALES THEN "BELOW AVERAGE"
       ELSE "EQUAL TO AVERAGE"
	END AS SALES_STATUS,
    TOTAL_SALES
FROM 
( SELECT DAY(transaction_date) AS DAYS_OF_MONTH,
			  SUM(transaction_qty * unit_price) AS TOTAL_SALES,
              AVG(SUM(transaction_qty * unit_price)) OVER() AS AVG_SALES
		FROM coffee_shop_sales
        WHERE MONTH(transaction_date) = 5
   GROUP BY DAY(transaction_date)
     ) AS SALES_DATA
ORDER BY DAYS_OF_MONTH;
     
      -- Sales performance over different product category --
SELECT product_category, ROUND(SUM(transaction_qty * unit_price),1) AS TOTAL_SALES   -- WHEN YOU DO CONCAT WITH 'K' AND ORDER BY DESC IT WILL DESC IN ALPHABETICAL ORDER 
                                                                                      -- BECAUSE CONCAT TURN THAT TOTAL_SALES INTO STRING.
  FROM coffee_shop_sales
  WHERE MONTH(transaction_date) = 5
  GROUP BY product_category
  ORDER BY TOTAL_SALES DESC; 
  
SELECT COUNT(*) 
FROM ( SELECT product_category, ROUND(SUM(transaction_qty * unit_price),1) AS TOTAL_SALES   
	FROM coffee_shop_sales
  WHERE MONTH(transaction_date) = 5
  GROUP BY product_category
  ORDER BY TOTAL_SALES DESC
  ) AS T; 
  
      -- TOP 10 PRODUCTS BY SALES --
SELECT product_type, ROUND(SUM(transaction_qty * unit_price),1) AS TOTAL_SALES  
   FROM coffee_shop_sales
   WHERE MONTH(transaction_date) = 5
   GROUP BY product_type
   ORDER BY TOTAL_SALES DESC
   LIMIT 10;
   
      -- Sales patten by days and hours -- 
SELECT SUM(transaction_qty * unit_price) AS TOTAL_SALES, SUM(transaction_qty) AS TOTAL_QUANTITY, COUNT(*) AS TOTAL_ORDERS
 FROM coffee_shop_sales
   WHERE MONTH(transaction_date) = 5
   AND DAYOFWEEK(transaction_date) = 2 -- MONDAY
   AND HOUR(TRANSACTION_TIME) = 8;
    
      -- Total sales for each hour --
SELECT HOUR(TRANSACTION_TIME) AS HOUR, SUM(transaction_qty * unit_price) AS TOTAL_SALES
  FROM coffee_shop_sales
   WHERE MONTH(transaction_date) = 5
   group by hour 
   ORDER BY HOUR;
   
      -- Total sales for each DAYS --
SELECT 
case WHEN DAYOFWEEK(transaction_date) = 2 THEN 'MONDAY'
     WHEN DAYOFWEEK(transaction_date) = 3 THEN 'TUESDAY'
     WHEN DAYOFWEEK(transaction_date) = 4 THEN 'WEDNESDAY'
     WHEN DAYOFWEEK(transaction_date) = 5 THEN 'THURSDAY'
     WHEN DAYOFWEEK(transaction_date) = 6 THEN 'FRIDAY'
     WHEN DAYOFWEEK(transaction_date) = 7 THEN 'SATURDAY'
     ELSE 'SUNDAY' END AS DAYS_OF_WEEK,
 SUM(transaction_qty * unit_price) AS TOTAL_SALES
FROM coffee_shop_sales
   WHERE MONTH(transaction_date) = 5
   group by DAYS_OF_WEEK;             -- WE DIDN'T ADD ORDER BY DAYS_OF_WEEK COZ THEN IT WILL ARRANGE IN ALPHABETICAL ORDER OF THE DAYS.