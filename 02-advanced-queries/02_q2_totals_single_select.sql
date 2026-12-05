/*
File:            02_q2_totals_single_select.sql
Description:     Q2 - Using a single SELECT, list total ordered units and price
                 of orders for each province and each part class where the part
                 unit price differs from the order price. Subtotals only for each
                 province and each part class - no grand total (GROUPING SETS).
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


SELECT c.custprov
     , p.partclass
     , SUM(op.orderqty)                 AS total_units
     , SUM(op.orderqty * op.orderprice) AS total_price
  FROM S11_150.sh_customer c
 INNER JOIN S11_150.sh_orders o
    ON c.custno = o.custno
 INNER JOIN S11_150.sh_orderprod op
    ON o.orderno = op.orderno
 INNER JOIN S11_150.sh_part p
    ON op.partno = p.partno
 WHERE p.unitprice <> op.orderprice
 GROUP BY GROUPING SETS ((c.custprov), (p.partclass))
 ORDER BY 1
        , 2;


/*
----------------------- Output begins ------------------------
CUSTPROV    PARTCLASS       TOTAL_UNITS    TOTAL_PRICE
___________ ____________ ______________ ______________
ON                                  200         7011.2
TX                                    2            298
            AP                        4         1604.2
            HW                      166            457
            KI                       32           5248

5 rows selected.
----------------------- Output ends   ------------------------
*/
