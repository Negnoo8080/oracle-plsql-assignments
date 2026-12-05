-- Question 4
-- Testing script

SET SERVEROUTPUT ON;
SET VERIFY OFF;
SET FEEDBACK ON;

PROMPT Testing Question 1 function

SELECT ng_nxt_car_serial('ACURA', '2023', 'Red', 'LEGEND') AS next_serial
FROM dual;


PROMPT Testing Question 2 procedure - failed NEW insert

DECLARE
    v_car     S11_150.SI_CAR%ROWTYPE;
    v_status  VARCHAR2(4000);
BEGIN
    v_car.carmake := 'ACURA';
    v_car.carmodel := 'LEGEND';
    v_car.caryear := '2026';
    v_car.extcolor := 'Blue';
    v_car.cartrim := 'Cream';
    v_car.enginetype := '3.5L V6';
    v_car.purchcost := 35000;
    v_car.freightcost := 1200;
    v_car.carlistprice := 42000;

    ng_maintain_car('NEW', v_car, 'XXXX', NULL, v_status);

    DBMS_OUTPUT.PUT_LINE('Failed NEW insert status: ' || v_status);
END;
/


PROMPT Testing Question 2 procedure - correct NEW insert

DECLARE
    v_car     S11_150.SI_CAR%ROWTYPE;
    v_option  S11_150.SI_OPTIONS.OPTIONCODE%TYPE;
    v_status  VARCHAR2(4000);
BEGIN
    SELECT optioncode
    INTO v_option
    FROM S11_150.SI_OPTIONS
    WHERE ROWNUM = 1;

    v_car.carserial := ng_nxt_car_serial('ACURA', '2026', 'Blue', 'LEGEND');
    v_car.custname := NULL;
    v_car.carmake := 'ACURA';
    v_car.carmodel := 'LEGEND';
    v_car.caryear := '2026';
    v_car.extcolor := 'Blue';
    v_car.cartrim := 'Cream';
    v_car.enginetype := '3.5L V6';
    v_car.purchcost := 35000;
    v_car.freightcost := 1200;
    v_car.carlistprice := 42000;

    ng_maintain_car('NEW', v_car, v_option, NULL, v_status);

    DBMS_OUTPUT.PUT_LINE('Correct NEW insert status: ' || v_status);
    DBMS_OUTPUT.PUT_LINE('New car serial: ' || v_car.carserial);
END;
/


PROMPT Testing Question 3 procedure - failed invoice

DECLARE
    v_sale       S11_150.SI_SALEINV%ROWTYPE;
    v_invoice_no S11_150.SI_SALEINV.SALEINVNO%TYPE;
    v_status     VARCHAR2(4000);
BEGIN
    v_sale.saledate := ADD_MONTHS(SYSDATE, -3);
    v_sale.salesman := 'TEST';
    v_sale.custname := 'BAD CUSTOMER';
    v_sale.carserial := 'BAD0000';
    v_sale.insfire := 'Y';
    v_sale.inscollision := 'Y';
    v_sale.insliability := 'Y';
    v_sale.insproperty := 'Y';
    v_sale.taxrate := 13;
    v_sale.licfee := 100;
    v_sale.discount := 0;
    v_sale.commission := 0;
    v_sale.carsaleprice := 42000;

    ng_create_sales_invoice(v_sale, NULL, NULL, NULL, v_invoice_no, v_status);

    DBMS_OUTPUT.PUT_LINE('Failed invoice no: ' || v_invoice_no);
    DBMS_OUTPUT.PUT_LINE('Failed invoice status: ' || v_status);
END;
/


PROMPT Testing Question 3 procedure - correct invoice

DECLARE
    v_sale       S11_150.SI_SALEINV%ROWTYPE;
    v_invoice_no S11_150.SI_SALEINV.SALEINVNO%TYPE;
    v_status     VARCHAR2(4000);
    v_option     S11_150.SI_OPTIONS.OPTIONCODE%TYPE;
    v_serial     S11_150.SI_CAR.CARSERIAL%TYPE;
    v_trade      S11_150.SI_CAR.CARSERIAL%TYPE;
BEGIN
    SELECT optioncode
    INTO v_option
    FROM S11_150.SI_OPTIONS
    WHERE ROWNUM = 1;

    SELECT custname
    INTO v_sale.custname
    FROM S11_150.SI_CUSTOMER
    WHERE ROWNUM = 1;

    SELECT carserial
    INTO v_serial
    FROM S11_150.SI_CAR
    WHERE custname IS NULL
    AND ROWNUM = 1;

    SELECT carserial
    INTO v_trade
    FROM S11_150.SI_CAR
    WHERE custname IS NOT NULL
    AND ROWNUM = 1;

    SELECT salesman
    INTO v_sale.salesman
    FROM S11_150.SI_SALEINV
    WHERE ROWNUM = 1;

    v_sale.saledate := SYSDATE;
    v_sale.carserial := v_serial;
    v_sale.insfire := 'Y';
    v_sale.inscollision := 'Y';
    v_sale.insliability := 'Y';
    v_sale.insproperty := 'Y';
    v_sale.taxrate := 13;
    v_sale.licfee := 100;
    v_sale.discount := 0;
    v_sale.commission := 500;
    v_sale.carsaleprice := 42000;

    ng_create_sales_invoice(v_sale, v_option, v_trade, 3000, v_invoice_no, v_status);

    DBMS_OUTPUT.PUT_LINE('Correct invoice no: ' || v_invoice_no);
    DBMS_OUTPUT.PUT_LINE('Correct invoice status: ' || v_status);
END;
/


COMMIT;