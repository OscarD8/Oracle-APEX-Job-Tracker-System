DROP TABLE order_line CASCADE CONSTRAINTS;
DROP TABLE order_header CASCADE CONSTRAINTS;
DROP TABLE job CASCADE CONSTRAINTS;
DROP TABLE client CASCADE CONSTRAINTS;
DROP TABLE expense_code CASCADE CONSTRAINTS;



----- TABLES -----
CREATE TABLE client (
  cl_id             NUMBER PRIMARY KEY,
  cl_name           VARCHAR2(200),
  cl_contact_email  VARCHAR2(200),
  cl_contact_no     VARCHAR2(50),
  cl_status         VARCHAR2(20),
  cl_region         VARCHAR2(100),
  CONSTRAINT cl_status_check CHECK (cl_status IN ('Active', 'Inactive', 'On-Hold'))
);

CREATE TABLE job (
  jo_id             NUMBER PRIMARY KEY, 
  jo_name           VARCHAR2(200),
  jo_desc           VARCHAR2(2000),
  jo_budget         NUMBER(15,2),
  jo_status         VARCHAR2(20),
  jo_date_opened    DATE,
  jo_date_closed    DATE,
  cl_id             NUMBER,
  CONSTRAINT fk_job_client FOREIGN KEY (cl_id) REFERENCES CLIENT (cl_id),
  CONSTRAINT jo_status_check CHECK (jo_status IN ('Open', 'Closed', 'Pending', 'Cancelled'))
);

CREATE TABLE expense_code (
  exp_code          VARCHAR2(5) PRIMARY KEY,
  exp_desc          VARCHAR2(200),
  exp_recharge_flag VARCHAR2(1),
  exp_status        VARCHAR2(20),
  CONSTRAINT expense_recharge_check CHECK (exp_recharge_flag IN ('Y', 'N')),
  CONSTRAINT expense_status_check CHECK (exp_status IN ('Active', 'Inactive'))
);

CREATE TABLE order_header (
  oh_id             NUMBER PRIMARY KEY,
  oh_ref            VARCHAR2(50),
  oh_date           DATE,
  oh_status         VARCHAR2(20),
  oh_gross_amount   NUMBER(15,2),
  oh_net_amount     NUMBER(15,2),
  oh_vat_amount     NUMBER(15,2),
  jo_id             NUMBER,
  CONSTRAINT fk_orderhead_job FOREIGN KEY (jo_id) REFERENCES JOB (jo_id),
  CONSTRAINT ck_oh_status CHECK (oh_status IN ('Draft', 'Invoiced', 'Paid', 'Cancelled'))
);

CREATE TABLE order_line (
  ol_id             NUMBER PRIMARY KEY,
  ol_unit_price     NUMBER(15,2),
  ol_desc           VARCHAR2(2000),
  ol_quantity       NUMBER,
  oh_id             NUMBER,
  exp_code          VARCHAR2(20),
  CONSTRAINT fk_orderline_orderhead FOREIGN KEY (oh_id) REFERENCES ORDER_HEADER (oh_id),
  CONSTRAINT fk_orderline_expcode FOREIGN KEY (exp_code) REFERENCES EXPENSE_CODE (exp_code)
);


----- SAMPLE DATA -----

-- Client 1: 2 Jobs
INSERT INTO client (cl_id, cl_name, cl_contact_email, cl_contact_no, cl_status, cl_region)
VALUES (10, '2K Interactive', 'accounts@2k.com', '020 7946 0001', 'Active', 'London');
-- Client 2: 1 Job
INSERT INTO client VALUES (20, 'Decathlon', 'marketing@decathlon.co.uk', '0161 496 0002', 'Active', 'Manchester');
-- Client 3: 0 Jobs
INSERT INTO client VALUES (30, 'Get Baked', 'contact@getbaked.com', '0113 496 0003', 'On-Hold', 'Leeds');


INSERT INTO job (jo_id, jo_name, jo_desc, jo_budget, jo_status, jo_date_opened, jo_date_closed, cl_id)
VALUES (100, 'Digital Marketing', 'Social media campaign for new product launch.', 10000.00, 'Open', TO_DATE('2025-09-01', 'YYYY-MM-DD'), NULL, 10);
INSERT INTO job VALUES (101, 'Logo Rebrand', 'Logo refresh for 2025.', 5000.00, 'Closed', TO_DATE('2025-01-10', 'YYYY-MM-DD'), TO_DATE('2025-03-15', 'YYYY-MM-DD'), 10);
INSERT INTO job VALUES (102, 'Catalogue Photoshoot', 'Location shoot in the Yorkshire Dales.', 15000.00, 'Open', TO_DATE('2026-01-05', 'YYYY-MM-DD'), NULL, 20);


INSERT INTO expense_code (exp_code, exp_desc, exp_recharge_flag, exp_status) 
VALUES ('DESI', 'Graphic Design Services', 'Y', 'Active');
INSERT INTO expense_code VALUES ('MKTG', 'Social Media', 'Y', 'Active');
INSERT INTO expense_code VALUES ('PRINT', 'Printing & Materials', 'Y', 'Active');
INSERT INTO expense_code VALUES ('INTL', 'Internal', 'N', 'Active');


-- 1000: Net 10,000.00 | VAT 2,000.00 | Gross 12,000.00
INSERT INTO order_header (oh_id, oh_ref, oh_date, oh_status, oh_gross_amount, oh_net_amount, oh_vat_amount, jo_id)
VALUES (1000, 'PO00001', TO_DATE('2026-01-12', 'YYYY-MM-DD'), 'Invoiced', 12000.00, 10000.00, 2000.00, 100);
-- Net 500.00 | VAT 100.00 | Gross 600.00
INSERT INTO order_header (oh_id, oh_ref, oh_date, oh_status, oh_gross_amount, oh_net_amount, oh_vat_amount, jo_id) 
VALUES (1001, 'PO00002', TO_DATE('2025-10-01', 'YYYY-MM-DD'), 'Draft', 600.00, 500.00, 100.00, 100);
-- Net 5,600.00 | VAT 1,120.00 | Gross 6,720.00
INSERT INTO order_header (oh_id, oh_ref, oh_date, oh_status, oh_gross_amount, oh_net_amount, oh_vat_amount, jo_id) 
VALUES (1002, 'PO00003', TO_DATE('2026-01-20', 'YYYY-MM-DD'), 'Paid', 6720.00, 5600.00, 1120.00, 102);
-- Net 100.00 | VAT 20.00 | Gross 120.00
INSERT INTO order_header (oh_id, oh_ref, oh_date, oh_status, oh_gross_amount, oh_net_amount, oh_vat_amount, jo_id) 
VALUES (1003, 'PO00004', TO_DATE('2026-01-20', 'YYYY-MM-DD'), 'Paid', 6720.00, 5600.00, 1120.00, 101);
-- Net 1000.00 | VAT 200.00 | Gross 1200.00
INSERT INTO order_header (oh_id, oh_ref, oh_date, oh_status, oh_gross_amount, oh_net_amount, oh_vat_amount, jo_id) 
VALUES (1004, 'PO00005', TO_DATE('2025-10-20', 'YYYY-MM-DD'), 'Paid', 1200.00, 1000.00, 200.00, 101);

INSERT INTO order_line (ol_id, ol_unit_price, ol_desc, ol_quantity, oh_id, exp_code)
VALUES (500, 5000.00, 'Instagram Ad Placement', 2, 1000, 'MKTG');
INSERT INTO order_line VALUES (501, 50.00, 'Designer Hours', 10, 1001, 'DESI');
INSERT INTO order_line VALUES (502, 2000.00, 'Print Batch (5000 units)', 1, 1002, 'PRINT');
INSERT INTO order_line VALUES (503, 1200.00, 'Office monitor replacements.', 3, 1002, 'INTL');
INSERT INTO order_line VALUES (504, 100, 'Maya Pro License.', 1, 1004, 'INTL');

COMMIT;



----- SEQUENCES -----
DROP SEQUENCE cl_seq;
CREATE SEQUENCE cl_seq START WITH 40 INCREMENT BY 10;

DROP SEQUENCE jo_seq;
CREATE SEQUENCE jo_seq START WITH 103;

DROP SEQUENCE oh_seq;
CREATE SEQUENCE oh_seq START WITH 1005;

DROP SEQUENCE ol_seq;
CREATE SEQUENCE ol_seq START WITH 505;

COMMIT;

CREATE OR REPLACE TRIGGER cl_T1
BEFORE INSERT ON CLIENT
FOR EACH ROW
BEGIN
  IF :NEW.cl_id IS NULL THEN
    SELECT cl_seq.NEXTVAL INTO :NEW.cl_id FROM SYS.DUAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER jo_T1
BEFORE INSERT ON JOB
FOR EACH ROW
BEGIN
  IF :NEW.jo_id IS NULL THEN
    SELECT jo_seq.NEXTVAL INTO :NEW.jo_id FROM SYS.DUAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER oh_T1
BEFORE INSERT ON ORDER_HEADER
FOR EACH ROW
BEGIN
  IF :NEW.oh_id IS NULL THEN
    SELECT oh_seq.NEXTVAL INTO :NEW.oh_id FROM SYS.DUAL;
  END IF;
END;
/

CREATE OR REPLACE TRIGGER ol_T1
BEFORE INSERT ON ORDER_LINE
FOR EACH ROW
BEGIN
  IF :NEW.ol_id IS NULL THEN
    SELECT ol_seq.NEXTVAL INTO :NEW.ol_id FROM SYS.DUAL;
  END IF;
END;
/

COMMIT;



----- VIEWS -----

-- Client Spend Current Month
CREATE OR REPLACE VIEW client_spend_current_month AS
SELECT
    TO_CHAR(SYSDATE, 'MON-YYYY') AS "Month",   
    cl.cl_name AS "Client", 
    SUM(oh.oh_gross_amount) AS "Monthly Spend"
FROM
    order_header oh, job j, client cl
WHERE
    oh.jo_id = j.jo_id 
    AND cl.cl_id = j.cl_id
    AND TO_CHAR(oh.oh_date, 'MON-YYYY') = TO_CHAR(SYSDATE, 'MON-YYYY') 
GROUP BY 
    TO_CHAR(SYSDATE, 'MON-YYYY'),
    cl.cl_name
ORDER BY
    TO_CHAR(SYSDATE, 'MON-YYYY');


-- Job Spend Current Month
CREATE OR REPLACE VIEW job_spend_current_month AS 
  SELECT
    TO_CHAR(SYSDATE, 'MON-YYYY') AS "Month",   
    j.jo_name || ' (' || cl.cl_name || ')' AS "Job", 
    SUM(oh.oh_gross_amount) AS "Monthly Spend"
FROM
    order_header oh, job j, client cl
WHERE
    oh.jo_id = j.jo_id 
    AND TO_CHAR(oh.oh_date, 'MON-YYYY') = TO_CHAR(SYSDATE, 'MON-YYYY') 
    AND cl.cl_id = j.cl_id
GROUP BY 
    TO_CHAR(SYSDATE, 'MON-YYYY'),
    j.jo_name || ' (' || cl.cl_name || ')'
ORDER BY
    TO_CHAR(SYSDATE, 'MON-YYYY');


-- Monthly Spend by Code
CREATE OR REPLACE VIEW monthly_spend_by_code AS
SELECT
    TO_CHAR(TRUNC(oh.oh_date, 'MM'), 'MM-YYYY') AS "label",    
    SUM(DECODE(ec.exp_code,'DESI',oh.oh_gross_amount,NULL)) AS "DESIGN",
    SUM(DECODE(ec.exp_code,'MKTG',oh.oh_gross_amount,NULL)) AS "MARKETING",
    SUM(DECODE(ec.exp_code,'PRINT',oh.oh_gross_amount,NULL)) AS "PRINT",
    SUM(DECODE(ec.exp_code,'INTL',oh.oh_gross_amount,NULL)) AS "INTERNAL"
FROM
    order_header oh, order_line ol, expense_code ec
WHERE
    oh.oh_id = ol.oh_id AND ol.exp_code = ec.exp_code
GROUP BY 
    TRUNC(oh.oh_date, 'MM')
ORDER BY
    TRUNC(oh.oh_date, 'MM');


-- Regional Activity
CREATE OR REPLACE VIEW regional_activity AS
SELECT 
    cl.cl_id AS "id",
    cl.cl_name AS "Client",
    'Activity' AS "Subtitle",
    cl.cl_region AS "Region",
    COUNT(j.jo_name) AS "Activity"
FROM
    job j, client cl
WHERE
    cl.cl_id = j.cl_id
GROUP BY
    cl.cl_id, cl.cl_name, cl.cl_region
ORDER BY
    COUNT(j.jo_name);


-- Client Activity
CREATE OR REPLACE VIEW top_client_activity AS
SELECT 
    cl.cl_id AS "id",
    'Total Jobs' as "Subtitle",
    COUNT(j.jo_id) AS "Activity",
    cl.cl_name AS "Client"
FROM
    job j, client cl
WHERE 
    j.cl_id = cl.cl_id
GROUP BY
    cl.cl_id,
    cl.cl_name;


-- Job Budget Check
CREATE OR REPLACE VIEW job_budget_check AS
SELECT  
    j.jo_id AS "id",
    j.jo_name AS "Job",
    j.jo_status AS "Status",
    j.jo_budget AS "Budget",
    SUM(o.oh_gross_amount) AS "Total Spend",
    -1 * (SUM(o.oh_gross_amount) - j.jo_budget) AS "Excess",
    cl.cl_name AS "Client"
FROM 
    job j, order_header o, client cl
WHERE
    j.cl_id = cl.cl_id AND j.jo_id = o.jo_id
GROUP BY
    j.jo_id,
    j.jo_name,
    j.jo_status,
    j.jo_budget,
    cl.cl_name
ORDER BY 
    j.jo_name;


-- Jobs over budget
CREATE OR REPLACE VIEW jobs_over_budget AS
SELECT 
    j.jo_id AS "id",
    j.jo_name AS "Job",
    j.jo_budget AS "Budget",
    SUM(o.oh_gross_amount) AS "Total Spend",
    -1 * (SUM(o.oh_gross_amount) - j.jo_budget) AS "Excess"
FROM
    job j, order_header o
WHERE
    j.jo_id = o.jo_id AND o.oh_gross_amount > j.jo_budget
GROUP BY
    j.jo_id, j.jo_name, j.jo_budget;



----- TRIGGERS -----

-- Order Header Amounts
CREATE OR REPLACE TRIGGER trig_update_order_totals
AFTER INSERT OR UPDATE OR DELETE ON order_line
FOR EACH ROW
DECLARE
    lv_oh_id order_line.oh_id%TYPE;
    lv_net NUMBER;
    lv_vat NUMBER;
    lv_gross NUMBER;
    lv_old_net NUMBER;
    lv_old_vat NUMBER;
    lv_old_gross NUMBER;
    lv_vat_rate NUMBER := 0.20;
    mutating_table EXCEPTION;
    invalid_order_amount EXCEPTION;
    invalid_order_qty EXCEPTION;
    null_exception EXCEPTION;
    PRAGMA EXCEPTION_INIT (mutating_table, -4091);
BEGIN
    -- Establish link to order_header and net totals based on DML operation
    IF DELETING THEN
        lv_oh_id := :OLD.oh_id;
        lv_net := -(NVL(:OLD.ol_unit_price * :OLD.ol_quantity, 0));
        DBMS_OUTPUT.PUT_LINE('NET value is: ' || lv_net);
    ELSE
        IF :NEW.ol_unit_price IS NULL OR :NEW.ol_quantity IS NULL THEN
            RAISE null_exception;
        ELSIF :NEW.ol_unit_price <= 0 THEN
            RAISE invalid_order_amount;
        ELSIF :NEW.ol_quantity <= 0 THEN
            RAISE invalid_order_qty;
        END IF;

        lv_oh_id := :NEW.oh_id;
        lv_net := :NEW.ol_unit_price * :NEW.ol_quantity;
        DBMS_OUTPUT.PUT_LINE('NET value is: ' || lv_net);
    END IF;

    -- Use Net to calculate VAT and Gross amounts of new or old entry
    lv_vat := lv_net * lv_vat_rate;
    lv_gross := lv_net + lv_vat;
    
    DBMS_OUTPUT.PUT_LINE('VAT value is: ' || lv_vat);
    DBMS_OUTPUT.PUT_LINE('Gross value is: ' || lv_gross);

    -- Update tables based on DML operation
    IF updating THEN
        -- Updates require old line amounts to be taken from the original value, before new line totals are added 
        lv_old_net := :OLD.ol_unit_price * :OLD.ol_quantity;
        lv_old_vat := (:OLD.ol_unit_price * :OLD.ol_quantity) * lv_vat_rate;
        lv_old_gross := lv_old_net + lv_old_vat;
        
        UPDATE order_header
        SET
            oh_net_amount = NVL(oh_net_amount,0) - lv_old_net + lv_net,
            oh_vat_amount = NVL(oh_vat_amount,0) - lv_old_vat + lv_vat,
            oh_gross_amount = NVL(oh_gross_amount,0) - lv_old_gross + lv_gross
        WHERE oh_id = lv_oh_id;
    ElSE
        UPDATE order_header
        SET 
            oh_net_amount = NVL(oh_net_amount,0) + lv_net,
            oh_vat_amount = NVL(oh_vat_amount,0) + lv_vat,
            oh_gross_amount = NVL(oh_gross_amount,0) + lv_gross
        WHERE oh_id = lv_oh_id;
    END IF;
EXCEPTION 
    WHEN invalid_order_amount THEN
        RAISE_APPLICATION_ERROR(-20010, 'Order line amount must be positive.');
    WHEN invalid_order_qty THEN
        RAISE_APPLICATION_ERROR(-20011, 'Order line quantity must be positive.');
    WHEN null_exception THEN 
        RAISE_APPLICATION_ERROR(-20012, 'Error: Null values entered in either quantity or unit price fields.');
    WHEN mutating_table THEN
        RAISE_APPLICATION_ERROR(-20012, 'The table is mutating.');
END;
/

------ Order Header Amounts Test Trigger
---- Test Setup
--CREATE TABLE tmporder_header AS SELECT * FROM order_header;
--CREATE TABLE tmporder_line AS SELECT * FROM order_line;
--
--DELETE FROM tmporder_header;
--DELETE FROM tmporder_line;
--
--INSERT INTO tmporder_header(oh_id, jo_id) VALUES (9999, 100); 
--INSERT INTO tmporder_header(oh_id, oh_gross_amount, oh_net_amount, oh_vat_amount, jo_id) VALUES (9998, 0, 0, 0, 100);

-- Test trigger
--CREATE OR REPLACE TRIGGER trig_update_order_totals_test
--AFTER INSERT OR UPDATE OR DELETE ON tmporder_line
--FOR EACH ROW
--DECLARE
--    lv_oh_id order_line.oh_id%TYPE;
--    lv_net NUMBER;
--    lv_vat NUMBER;
--    lv_gross NUMBER;
--    lv_old_net NUMBER;
--    lv_old_vat NUMBER;
--    lv_old_gross NUMBER;
--    lv_vat_rate NUMBER := 0.20;
--    mutating_table EXCEPTION;
--    invalid_order_amount EXCEPTION;
--    invalid_order_qty EXCEPTION;
--    null_exception EXCEPTION;
--    PRAGMA EXCEPTION_INIT (mutating_table, -4091);
--BEGIN
--    -- Establish link to order_header and net totals based on DML operation
--    IF DELETING THEN
--        lv_oh_id := :OLD.oh_id;
--        lv_net := -(NVL(:OLD.ol_unit_price * :OLD.ol_quantity, 0));
--        DBMS_OUTPUT.PUT_LINE('NET value is: ' || lv_net);
--    ELSE
--        IF :NEW.ol_unit_price IS NULL OR :NEW.ol_quantity IS NULL THEN
--            RAISE null_exception;
--        ELSIF :NEW.ol_unit_price <= 0 THEN
--            RAISE invalid_order_amount;
--        ELSIF :NEW.ol_quantity <= 0 THEN
--            RAISE invalid_order_qty;
--        END IF;
--
--        lv_oh_id := :NEW.oh_id;
--        lv_net := :NEW.ol_unit_price * :NEW.ol_quantity;
--        DBMS_OUTPUT.PUT_LINE('NET value is: ' || lv_net);
--    END IF;
--
--    -- Use Net to calculate VAT and Gross amounts of new or old entry
--    lv_vat := lv_net * lv_vat_rate;
--    lv_gross := lv_net + lv_vat;
--    
--    DBMS_OUTPUT.PUT_LINE('VAT value is: ' || lv_vat);
--    DBMS_OUTPUT.PUT_LINE('Gross value is: ' || lv_gross);
--
--    -- Update tables based on DML operation
--    IF updating THEN
--        -- Updates require old line amounts to be taken from the original value, before new line totals are added 
--        lv_old_net := :OLD.ol_unit_price * :OLD.ol_quantity;
--        lv_old_vat := (:OLD.ol_unit_price * :OLD.ol_quantity) * lv_vat_rate;
--        lv_old_gross := lv_old_net + lv_old_vat;
--        
--        UPDATE tmporder_header
--        SET
--            oh_net_amount = NVL(oh_net_amount,0) - lv_old_net + lv_net,
--            oh_vat_amount = NVL(oh_vat_amount,0) - lv_old_vat + lv_vat,
--            oh_gross_amount = NVL(oh_gross_amount,0) - lv_old_gross + lv_gross
--        WHERE oh_id = lv_oh_id;
--    ElSE
--        UPDATE tmporder_header
--        SET 
--            oh_net_amount = NVL(oh_net_amount,0) + lv_net,
--            oh_vat_amount = NVL(oh_vat_amount,0) + lv_vat,
--            oh_gross_amount = NVL(oh_gross_amount,0) + lv_gross
--        WHERE oh_id = lv_oh_id;
--    END IF;
--EXCEPTION 
--    WHEN invalid_order_amount THEN
--        RAISE_APPLICATION_ERROR(-20010, 'Order line amount must be positive.');
--    WHEN invalid_order_qty THEN
--        RAISE_APPLICATION_ERROR(-20011, 'Order line quantity must be positive.');
--    WHEN null_exception THEN 
--        RAISE_APPLICATION_ERROR(-20012, 'Error: Null values entered in either quantity or unit price fields.');
--    WHEN mutating_table THEN
--        RAISE_APPLICATION_ERROR(-20012, 'The table is mutating.');
--END;
--/

---- TEST INSERT
---- Positive Amount (Net: 200 | Vat: 40 | Gross: 240)
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, 100, 2, 9999);
---- Negative Amount/Quantity (no change as negative order line amounts should be rejected)
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, -200, -2, 9999);
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, 200, -2, 9999);
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, -200, -2, 9998);
---- Boundary Order amount of zero (Application Error)
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, 0, 1, 9999);
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, 1, 0, 9999);
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, 0, 0, 9998);
---- NULL
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, 0, NULL, 9998);
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, NULL, 0, 9998);
--INSERT INTO tmporder_line(ol_id, ol_unit_price, ol_quantity, oh_id) VALUES (1, NULL, NULL, 9998);

---- TEST UPDATE
---- Positive (Net: 100 | Vat: 20 | Gross: 120)
--UPDATE tmporder_line SET ol_unit_price = 50 WHERE ol_id = 1;
---- Negative Amount/Quantity (Application Error)
--UPDATE tmporder_line SET ol_unit_price = -1 WHERE ol_id = 1;
--UPDATE tmporder_line SET ol_quantity = -1 WHERE ol_id = 1;
--UPDATE tmporder_line SET ol_unit_price = 0 WHERE ol_id = 1;
--UPDATE tmporder_line SET ol_quantity = 0 WHERE ol_id = 1;
---- NULL (application error)
--UPDATE tmporder_line SET ol_unit_price = NULL;
--
---- TEST DELETE
---- Order Header totals reduced to 0.
--DELETE FROM tmporder_line WHERE ol_id = 1;


-- Status Validations
CREATE OR REPLACE TRIGGER trig_check_order_status
BEFORE INSERT OR UPDATE OR DELETE ON order_line
FOR EACH ROW
DECLARE
    v_trg_action VARCHAR(6);
    lv_oh_id order_header.oh_id%TYPE;
    lv_status order_header.oh_status%TYPE;
BEGIN
    IF updating
        THEN v_trg_action := 'UPDATE';
    ELSIF deleting
        THEN v_trg_action := 'DELETE';
    ELSIF inserting
        THEN v_trg_action := 'INSERT';
    ELSE
        v_trg_action := NULL;
    END IF;

    IF v_trg_action IN ('DELETE','UPDATE') THEN
        SELECT oh_id INTO lv_oh_id
        FROM order_header
        WHERE oh_id = :OLD.oh_id;
    ELSE
        SELECT oh_id INTO lv_oh_id
        FROM order_header
        WHERE oh_id = :NEW.oh_id;
    END IF;

    SELECT oh_status INTO lv_status
    FROM order_header
    WHERE oh_id = lv_oh_id;

    IF lv_status NOT IN ('Draft') THEN
        RAISE_APPLICATION_ERROR(-20003, 'Cannot adjust order lines for an order with status: ' || lv_status);
    END IF;
END;
/
---- Success
--INSERT INTO order_line(ol_id, ol_unit_price, ol_quantity, oh_id, exp_code) VALUES(9997, 100, 1, 1002, 'MKTG');
---- Failure
--INSERT INTO order_line(ol_id, ol_unit_price, ol_quantity, oh_id, exp_code) VALUES(9998, 100, 1, 1000, 'MKTG');



CREATE OR REPLACE TRIGGER trig_check_expense_active
BEFORE INSERT OR UPDATE ON order_line
FOR EACH ROW
DECLARE
    lv_status expense_code.exp_status%TYPE;
BEGIN
    SELECT exp_status INTO lv_status
    FROM expense_code 
    WHERE exp_code = :NEW.exp_code;

    IF lv_status = 'Inactive' THEN
        RAISE_APPLICATION_ERROR(-20003, 'Cannot use an expense code with status: ' || lv_status);
    END IF;
END;
/
---- Success
--INSERT INTO order_line(ol_id, ol_unit_price, ol_quantity, oh_id, exp_code) VALUES(9996, 100, 1, 1002, 'PRINT');
---- Failure
--INSERT INTO order_line(ol_id, ol_unit_price, ol_quantity, oh_id, exp_code) VALUES(9995, 100, 1, 1002, 'LISCE');


CREATE OR REPLACE TRIGGER trig_check_job_status
BEFORE INSERT OR UPDATE OR DELETE ON order_header
FOR EACH ROW
DECLARE
    v_trg_action VARCHAR(6);
    lv_jo_id job.jo_id%TYPE;
    lv_status job.jo_status%TYPE;
BEGIN
    IF updating
        THEN v_trg_action := 'UPDATE';
    ELSIF deleting
        THEN v_trg_action := 'DELETE';
    ELSIF inserting
        THEN v_trg_action := 'INSERT';
    ELSE
        v_trg_action := NULL;
    END IF;

    IF v_trg_action IN ('DELETE','UPDATE') THEN
        SELECT jo_id INTO lv_jo_id
        FROM job
        WHERE jo_id = :OLD.jo_id;
    ELSE
        SELECT jo_id INTO lv_jo_id
        FROM job
        WHERE jo_id = :NEW.jo_id;
    END IF;

    SELECT jo_status INTO lv_status 
    FROM job
    WHERE jo_id = :NEW.jo_id;

    IF lv_status IN ('Closed') THEN
        RAISE_APPLICATION_ERROR(-20003, 'Cannot perform an action for an order against a job with status: ' || lv_status);
    END IF;
END;
/
---- Success
--INSERT INTO order_header (oh_id, oh_ref, oh_date, oh_status, jo_id)
--VALUES (9999, 'PO00099', TO_DATE('2025-10-20', 'YYYY-MM-DD'), 'Paid', 102);
---- Failure
--INSERT INTO order_header (oh_id, oh_ref, oh_date, oh_status, jo_id)
--VALUES (9999, 'PO00999', TO_DATE('2025-10-20', 'YYYY-MM-DD'), 'Paid', 101);


CREATE OR REPLACE TRIGGER trig_check_client_status
BEFORE INSERT OR UPDATE ON job
FOR EACH ROW
DECLARE
    lv_status client.cl_status%TYPE;
BEGIN
    SELECT cl_status INTO lv_status
    FROM client
    WHERE cl_id = :NEW.cl_id;

    IF lv_status = 'Inactive' THEN
        RAISE_APPLICATION_ERROR(-20003, 'Cannot add a job line to a client with status: ' || lv_status);
    END IF;
END;
/
---- Success
--INSERT INTO job VALUES (999, 'Logo Rebrand (2024)', 'Logo refresh for 2024.', 5000.00, 'Closed', TO_DATE('2025-01-10', 'YYYY-MM-DD'), TO_DATE('2025-03-15', 'YYYY-MM-DD'), 10);
---- Failure
--INSERT INTO job (jo_id, jo_name, jo_desc, jo_budget, jo_status, jo_date_opened, jo_date_closed, cl_id)
--VALUES (998, 'Digital Marketing', 'Social media campaign for new product launch.', 50000.00, 'Open', TO_DATE('2025-09-01', 'YYYY-MM-DD'), NULL, 30);