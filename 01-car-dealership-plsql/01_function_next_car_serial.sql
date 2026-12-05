-- Question 1
-- Stored function to generate the next available car serial number

CREATE OR REPLACE FUNCTION ng_nxt_car_serial
(
    p_make  IN S11_150.SI_CAR.CARMAKE%TYPE,
    p_year  IN S11_150.SI_CAR.CARYEAR%TYPE,
    p_color IN S11_150.SI_CAR.EXTCOLOR%TYPE,
    p_model IN S11_150.SI_CAR.CARMODEL%TYPE
)
RETURN VARCHAR2
IS
    v_prefix      VARCHAR2(7);
    v_next_num    NUMBER;
    v_new_serial  VARCHAR2(8);
BEGIN
    v_prefix :=
        UPPER(
            SUBSTR(TRIM(p_make), 1, 1) ||
            SUBSTR(TRIM(p_year), 3, 2) ||
            SUBSTR(TRIM(p_color), 1, 1) ||
            SUBSTR(TRIM(p_model), 1, 3)
        );

    SELECT NVL(MAX(TO_NUMBER(SUBSTR(TRIM(carserial), 8))), -1) + 1
    INTO v_next_num
    FROM S11_150.SI_CAR
    WHERE TRIM(carserial) LIKE v_prefix || '%';

    v_new_serial := v_prefix || v_next_num;

    RETURN v_new_serial;
END;
/