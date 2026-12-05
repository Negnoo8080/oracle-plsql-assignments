/*
File:            05_q5_running_total_analytic.sql
Description:     Q5 - Using analytic functions, for each customer from the city
                 of Mississauga, return the order number, order total, the
                 cumulative total, and the difference between that order total
                 and the average order total of orders placed in that city.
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


SELECT o.orderno
     , SUM(op.orderqty * op.orderprice)                          AS order_total
     , SUM(SUM(op.orderqty * op.orderprice)) OVER (ORDER BY o.orderno
             ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)   AS cumulative_total
     , ROUND(SUM(op.orderqty * op.orderprice)
               - AVG(SUM(op.orderqty * op.orderprice)) OVER (), 2) AS diff_from_avg
  FROM S11_150.sh_customer c
 INNER JOIN S11_150.sh_orders o
    ON c.custno = o.custno
 INNER JOIN S11_150.sh_orderprod op
    ON o.orderno = op.orderno
 WHERE c.custcity = 'Mississauga'
 GROUP BY o.orderno
 ORDER BY o.orderno;


/*
----------------------- Output begins ------------------------
   ORDERNO    ORDER_TOTAL    CUMULATIVE_TOTAL    DIFF_FROM_AVG
__________ ______________ ___________________ ________________
         7        4979.98             4979.98          3387.57
        11             90             5069.98         -1502.41
        15         599.96             5669.94          -992.45
.....
       730         7739.8           234528.89          6147.39
       731         7739.8           242268.69          6147.39
       732         7739.8           250008.49          6147.39

157 rows selected.
----------------------- Output ends   ------------------------
*/
