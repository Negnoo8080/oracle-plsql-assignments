/*
File:            03_q3_analytic_functions.sql
Description:     Q3 - Using analytic functions in a single SELECT, display the
                 highest and lowest order total for each customer city and rank
                 the cities by their highest order total in descending order.
*/

SET LINESIZE 132
-- controls where lines wrap
SET PAGESIZE 255
-- controls how often headers appear
SET SERVEROUTPUT ON
-- enables dbms_output.put_line results
SET VERIFY ON
-- enables old:/new: substitution results
SET FEEDBACK ON
-- provides feedback like records selected


SELECT custcity
     , MAX(order_total)                             AS highest_order_total
     , MIN(order_total)                             AS lowest_order_total
     , RANK() OVER (ORDER BY MAX(order_total) DESC) AS city_rank
  FROM (SELECT c.custcity
             , o.orderno
             , SUM(op.orderqty * op.orderprice) AS order_total
          FROM S11_150.sh_customer c
         INNER JOIN S11_150.sh_orders o
            ON c.custno = o.custno
         INNER JOIN S11_150.sh_orderprod op
            ON o.orderno = op.orderno
         GROUP BY c.custcity
                , o.orderno)
 GROUP BY custcity
 ORDER BY city_rank;


/*
----------------------- Output begins ------------------------
CUSTCITY            HIGHEST_ORDER_TOTAL    LOWEST_ORDER_TOTAL    CITY_RANK
________________ ______________________ _____________________ ____________
Brampton                          15000                  3.35            1
Oakville                        13584.9                  0.69            2
Mississauga                        9999                  0.64            3
-- ... 43 rows redacted ...
Vaughan                            3.98                  0.65           47
Markham                             1.1                   1.1           48
Timbuktu                           0.65                  0.65           49

49 rows selected.
----------------------- Output ends   ------------------------
*/
