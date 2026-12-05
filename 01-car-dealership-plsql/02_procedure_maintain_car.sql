-- Question 2
-- Stored procedure to maintain car, purchase invoice, and base option

CREATE OR REPLACE PROCEDURE ng_maintain_car
(
    p_action   IN VARCHAR2,
    p_car      IN S11_150.SI_CAR%ROWTYPE,
    p_option1  IN S11_150.SI_OPTIONS.OPTIONCODE%TYPE DEFAULT NULL,
    p_option2  IN S11_150.SI_OPTIONS.OPTIONCODE%TYPE DEFAULT NULL,
    p_status   OUT VARCHAR2
)
IS
    v_action          VARCHAR2(20);
    v_customer_count  NUMBER;
    v_car_count       NUMBER;
    v_option_count    NUMBER;
    v_serial          S11_150.SI_CAR.CARSERIAL%TYPE;
    v_purchinvno      S11_150.SI_PURCHINV.PURCHINVNO%TYPE;
BEGIN
    v_action := UPPER(TRIM(p_action));
    p_status := NULL;

    IF v_action NOT IN ('NEW', 'SALE', 'TRADEIN', 'SERVICE') THEN
        p_status := 'BAD VALUES';
        RETURN;
    END IF;

    IF p_car.carmake IS NULL
       OR p_car.carmodel IS NULL
       OR p_car.caryear IS NULL
       OR p_car.extcolor IS NULL
       OR p_car.cartrim IS NULL
       OR p_car.enginetype IS NULL THEN
        p_status := 'MISSING VALUES';
        RETURN;
    END IF;

    IF p_option1 IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_option_count
        FROM S11_150.SI_OPTIONS
        WHERE optioncode = p_option1;

        IF v_option_count = 0 THEN
            p_status := 'BAD OPTIONS';
            RETURN;
        END IF;
    END IF;

    IF p_option2 IS NOT NULL THEN
        SELECT COUNT(*)
        INTO v_option_count
        FROM S11_150.SI_OPTIONS
        WHERE optioncode = p_option2;

        IF v_option_count = 0 THEN
            p_status := 'BAD OPTIONS';
            RETURN;
        END IF;
    END IF;

    IF v_action = 'NEW' THEN

        v_serial := NVL(
            p_car.carserial,
            ng_nxt_car_serial(p_car.carmake, p_car.caryear, p_car.extcolor, p_car.carmodel)
        );

        SELECT COUNT(*)
        INTO v_car_count
        FROM S11_150.SI_CAR
        WHERE carserial = v_serial;

        IF v_car_count > 0 THEN
            p_status := 'BAD SERIAL NUMBER';
            RETURN;
        END IF;

        INSERT INTO S11_150.SI_PURCHINV
        (
            purchfrom,
            purchdate
        )
        VALUES
        (
            SUBSTR(p_car.carmake, 1, 15),
            SYSDATE
        )
        RETURNING purchinvno INTO v_purchinvno;

        INSERT INTO S11_150.SI_CAR
        (
            carserial,
            custname,
            carmake,
            carmodel,
            caryear,
            extcolor,
            cartrim,
            enginetype,
            purchinvno,
            purchcost,
            freightcost,
            carlistprice
        )
        VALUES
        (
            v_serial,
            NULL,
            p_car.carmake,
            p_car.carmodel,
            p_car.caryear,
            p_car.extcolor,
            p_car.cartrim,
            p_car.enginetype,
            v_purchinvno,
            p_car.purchcost,
            p_car.freightcost,
            p_car.carlistprice
        );

        IF p_option1 IS NOT NULL THEN
            INSERT INTO S11_150.SI_BASEOPTION
            (
                optioncode,
                carserial
            )
            VALUES
            (
                p_option1,
                v_serial
            );
        END IF;

        IF p_option2 IS NOT NULL THEN
            INSERT INTO S11_150.SI_BASEOPTION
            (
                optioncode,
                carserial
            )
            VALUES
            (
                p_option2,
                v_serial
            );
        END IF;

        p_status := 'SUCCESS';

    ELSIF v_action = 'SALE' THEN

        IF p_car.custname IS NULL THEN
            p_status := 'BAD CUSTOMER';
            RETURN;
        END IF;

        SELECT COUNT(*)
        INTO v_customer_count
        FROM S11_150.SI_CUSTOMER
        WHERE custname = p_car.custname;

        IF v_customer_count = 0 THEN
            p_status := 'BAD CUSTOMER';
            RETURN;
        END IF;

        SELECT COUNT(*)
        INTO v_car_count
        FROM S11_150.SI_CAR
        WHERE carserial = p_car.carserial;

        IF v_car_count = 0 THEN
            p_status := 'BAD SERIAL NUMBER';
            RETURN;
        END IF;

        SELECT COUNT(*)
        INTO v_car_count
        FROM S11_150.SI_CAR
        WHERE carserial = p_car.carserial
        AND custname IS NULL;

        IF v_car_count = 0 THEN
            p_status := 'CAR NOT FOR SALE';
            RETURN;
        END IF;

        UPDATE S11_150.SI_CAR
        SET custname = p_car.custname
        WHERE carserial = p_car.carserial;

        p_status := 'SUCCESS';

    ELSIF v_action = 'TRADEIN' THEN

        v_serial := NVL(
            p_car.carserial,
            ng_nxt_car_serial(p_car.carmake, p_car.caryear, p_car.extcolor, p_car.carmodel)
        );

        SELECT COUNT(*)
        INTO v_car_count
        FROM S11_150.SI_CAR
        WHERE carserial = v_serial;

        IF v_car_count > 0 THEN
            p_status := 'BAD SERIAL NUMBER';
            RETURN;
        END IF;

        INSERT INTO S11_150.SI_CAR
        (
            carserial,
            custname,
            carmake,
            carmodel,
            caryear,
            extcolor,
            cartrim,
            enginetype,
            purchcost,
            freightcost,
            carlistprice
        )
        VALUES
        (
            v_serial,
            p_car.custname,
            p_car.carmake,
            p_car.carmodel,
            p_car.caryear,
            p_car.extcolor,
            p_car.cartrim,
            p_car.enginetype,
            p_car.purchcost,
            p_car.freightcost,
            p_car.carlistprice
        );

        p_status := 'SUCCESS';

    ELSIF v_action = 'SERVICE' THEN

        SELECT COUNT(*)
        INTO v_customer_count
        FROM S11_150.SI_CUSTOMER
        WHERE custname = p_car.custname;

        IF v_customer_count = 0 THEN
            p_status := 'BAD CUSTOMER';
            RETURN;
        END IF;

        SELECT COUNT(*)
        INTO v_car_count
        FROM S11_150.SI_CAR
        WHERE carserial = p_car.carserial;

        IF v_car_count = 0 THEN
            p_status := 'BAD SERIAL NUMBER';
            RETURN;
        END IF;

        p_status := 'SUCCESS';
    END IF;

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        p_status := 'BAD SERIAL NUMBER';

    WHEN VALUE_ERROR THEN
        p_status := 'BAD VALUES';

    WHEN OTHERS THEN
        p_status := 'BAD VALUES';
END;
/