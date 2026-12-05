-- Question 3
-- Stored procedure to create a sales invoice, invoice option, and trade-in

CREATE OR REPLACE PROCEDURE ng_create_sales_invoice
(
    p_sale       IN S11_150.SI_SALEINV%ROWTYPE,
    p_option1    IN S11_150.SI_OPTIONS.OPTIONCODE%TYPE DEFAULT NULL,
    p_tradecar   IN S11_150.SI_CAR.CARSERIAL%TYPE DEFAULT NULL,
    p_tradeallow IN S11_150.SI_TRADEINV.TRADEALLOW%TYPE DEFAULT NULL,
    p_invoice_no OUT S11_150.SI_SALEINV.SALEINVNO%TYPE,
    p_status     OUT VARCHAR2
)
IS
    v_customer_count NUMBER;
    v_car_count      NUMBER;
    v_option_count   NUMBER;
    v_option_price   S11_150.SI_INVOPTION.OPTIONPRICE%TYPE;
BEGIN
    p_status := NULL;
    p_invoice_no := NULL;

    IF p_sale.custname IS NULL
       OR p_sale.carserial IS NULL
       OR p_sale.saledate IS NULL
       OR p_sale.salesman IS NULL THEN
        p_status := 'BAD ORDER';
        RETURN;
    END IF;

    IF p_sale.saledate < ADD_MONTHS(SYSDATE, -2)
       OR p_sale.saledate > SYSDATE + 15 THEN
        p_status := 'BAD INVOICE DATE';
        RETURN;
    END IF;

    SELECT COUNT(*)
    INTO v_customer_count
    FROM S11_150.SI_CUSTOMER
    WHERE custname = p_sale.custname;

    IF v_customer_count = 0 THEN
        p_status := 'BAD ORDER';
        RETURN;
    END IF;

    SELECT COUNT(*)
    INTO v_car_count
    FROM S11_150.SI_CAR
    WHERE carserial = p_sale.carserial
    AND custname IS NULL;

    IF v_car_count = 0 THEN
        p_status := 'BAD SERIAL';
        RETURN;
    END IF;

    IF p_option1 IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_option_count
        FROM S11_150.SI_OPTIONS
        WHERE optioncode = p_option1;

        IF v_option_count = 0 THEN
            p_status := 'BAD OPTION';
            RETURN;
        END IF;

        SELECT optionlistprice
        INTO v_option_price
        FROM S11_150.SI_OPTIONS
        WHERE optioncode = p_option1;
    END IF;

    IF p_tradecar IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_car_count
        FROM S11_150.SI_CAR
        WHERE carserial = p_tradecar;

        IF v_car_count = 0 THEN
            p_status := 'BAD SERIAL';
            RETURN;
        END IF;
    END IF;

    INSERT INTO S11_150.SI_SALEINV
    (
        saledate,
        salesman,
        custname,
        carserial,
        insfire,
        inscollision,
        insliability,
        insproperty,
        taxrate,
        licfee,
        discount,
        commission,
        carsaleprice
    )
    VALUES
    (
        p_sale.saledate,
        p_sale.salesman,
        p_sale.custname,
        p_sale.carserial,
        p_sale.insfire,
        p_sale.inscollision,
        p_sale.insliability,
        p_sale.insproperty,
        p_sale.taxrate,
        p_sale.licfee,
        p_sale.discount,
        p_sale.commission,
        p_sale.carsaleprice
    )
    RETURNING saleinvno INTO p_invoice_no;

    IF p_option1 IS NOT NULL THEN
        INSERT INTO S11_150.SI_INVOPTION
        (
            saleinvno,
            optioncode,
            optionprice
        )
        VALUES
        (
            p_invoice_no,
            p_option1,
            v_option_price
        );
    END IF;

    IF p_tradecar IS NOT NULL THEN
        INSERT INTO S11_150.SI_TRADEINV
        (
            saleinvno,
            carserial,
            tradeallow
        )
        VALUES
        (
            p_invoice_no,
            p_tradecar,
            p_tradeallow
        );
    END IF;

    UPDATE S11_150.SI_CAR
    SET custname = p_sale.custname
    WHERE carserial = p_sale.carserial;

    p_status := 'SUCCESS';

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_status := 'BAD SERIAL';

    WHEN VALUE_ERROR THEN
        p_status := 'BAD INVOICE DATE';

    WHEN OTHERS THEN
        p_status := 'BAD SERIAL';
END;
/