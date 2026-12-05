/*
File:            04_q4_top_customer_analytic.sql
Description:     Q4 - Using analytic functions, return the name of the customer
                 who placed the 15th most expensive order.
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


SELECT custname
  FROM (SELECT c.custname
             , ROW_NUMBER() OVER (ORDER BY SUM(op.orderqty * op.orderprice) DESC
                                          , o.orderno) AS order_rank
          FROM S11_150.sh_customer c
         INNER JOIN S11_150.sh_orders o
            ON c.custno = o.custno
         INNER JOIN S11_150.sh_orderprod op
            ON o.orderno = op.orderno
         GROUP BY o.orderno
                , c.custname)
 WHERE order_rank = 15;


/*
----------------------- Output begins ------------------------
CUSTNAME
___________________
Anakin Skywalker

1 row selected.
----------------------- Output ends   ------------------------
*/
