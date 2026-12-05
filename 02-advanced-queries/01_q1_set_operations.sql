/*
File:            01_q1_set_operations.sql
Description:     Q1 - Using SET operations, display a list of customers whose
                 custno starts with B and any part class of PARTs that they
                 have NOT ordered.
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


SELECT c.custno
     , p.partclass
  FROM S11_150.sh_customer c
 CROSS JOIN (SELECT DISTINCT partclass
               FROM S11_150.sh_part) p
 WHERE c.custno LIKE 'B%'
MINUS
SELECT o.custno
     , pt.partclass
  FROM S11_150.sh_orders o
 INNER JOIN S11_150.sh_orderprod op
    ON o.orderno = op.orderno
 INNER JOIN S11_150.sh_part pt
    ON op.partno = pt.partno
 WHERE o.custno LIKE 'B%'
 ORDER BY 1
        , 2;


/*
----------------------- Output begins ------------------------
CUSTNO    PARTCLASS
_________ ____________
B10059    AP
B10059    HW
B10059    KI
-- ... 65 rows redacted ...
B65674    AP
B65674    HW
B65674    SP

71 rows selected.
----------------------- Output ends   ------------------------
*/
