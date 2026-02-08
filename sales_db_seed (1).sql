/* =========================================================
   sales_db_seed.sql (MySQL 8.0+)

   This script:
   1) Creates database sales_db
   2) Creates tables: customer, vendor, product, invoice, line
   3) Creates indexes for foreign keys
   4) Inserts sample data (consistent with foreign keys)

   Run:
     mysql -u root -p < sales_db_seed.sql
   or inside MySQL:
     SOURCE /full/path/to/sales_db_seed.sql;
   ========================================================= */

/* =========================================================
   1) CREATE DATABASE
   ========================================================= */
DROP DATABASE IF EXISTS sales_db;
CREATE DATABASE sales_db;
USE sales_db;

START TRANSACTION;

/* =========================================================
   2) CREATE TABLES
   Order matters because of foreign keys.
   ========================================================= */

-- Drop tables if re-running inside existing DB
DROP TABLE IF EXISTS `line`;
DROP TABLE IF EXISTS `invoice`;
DROP TABLE IF EXISTS `product`;
DROP TABLE IF EXISTS `vendor`;
DROP TABLE IF EXISTS `customer`;

/* ---------- CUSTOMER ---------- */
CREATE TABLE `customer` (
  `cus_code`     INT PRIMARY KEY,
  `cus_lname`    VARCHAR(30) NOT NULL,
  `cus_fname`    VARCHAR(30) NOT NULL,
  `cus_initial`  CHAR(1),
  `cus_areacode` CHAR(3),
  `cus_phone`    VARCHAR(15),
  `cus_balance`  DECIMAL(12,2) DEFAULT 0.00
) ENGINE=InnoDB;

/* ---------- VENDOR ---------- */
CREATE TABLE `vendor` (
  `v_code`     INT PRIMARY KEY,
  `v_name`     VARCHAR(60) NOT NULL,
  `v_contact`  VARCHAR(60),
  `v_areacode` CHAR(3),
  `v_phone`    VARCHAR(15),
  `v_state`    CHAR(2),
  `v_order`    VARCHAR(20)
) ENGINE=InnoDB;

/* ---------- PRODUCT ---------- */
CREATE TABLE `product` (
  `p_code`      VARCHAR(15) PRIMARY KEY,
  `p_descript`  VARCHAR(100) NOT NULL,
  `p_indate`    DATE,
  `p_qoh`       INT DEFAULT 0,
  `p_min`       INT DEFAULT 0,
  `p_price`     DECIMAL(12,2) NOT NULL,
  `p_discount`  DECIMAL(5,2) DEFAULT 0.00,
  `v_code`      INT NOT NULL,

  CONSTRAINT `fk_product_vendor`
    FOREIGN KEY (`v_code`)
    REFERENCES `vendor`(`v_code`)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

  CONSTRAINT `chk_product_discount`
    CHECK (`p_discount` >= 0 AND `p_discount` <= 1)
) ENGINE=InnoDB;

/* ---------- INVOICE ---------- */
CREATE TABLE `invoice` (
  `inv_number` INT PRIMARY KEY,
  `cus_code`   INT NOT NULL,
  `inv_date`   DATE NOT NULL,

  CONSTRAINT `fk_invoice_customer`
    FOREIGN KEY (`cus_code`)
    REFERENCES `customer`(`cus_code`)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

/* ---------- LINE ---------- */
CREATE TABLE `line` (
  `inv_number`  INT NOT NULL,
  `line_number` INT NOT NULL,
  `p_code`      VARCHAR(15) NOT NULL,
  `line_units`  INT NOT NULL,
  `line_price`  DECIMAL(12,2) NOT NULL,

  CONSTRAINT `pk_line`
    PRIMARY KEY (`inv_number`, `line_number`),

  CONSTRAINT `fk_line_invoice`
    FOREIGN KEY (`inv_number`)
    REFERENCES `invoice`(`inv_number`)
    ON UPDATE CASCADE
    ON DELETE CASCADE,

  CONSTRAINT `fk_line_product`
    FOREIGN KEY (`p_code`)
    REFERENCES `product`(`p_code`)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

  CONSTRAINT `chk_line_units`
    CHECK (`line_units` > 0),

  CONSTRAINT `chk_line_price`
    CHECK (`line_price` >= 0)
) ENGINE=InnoDB;

/* =========================================================
   3) INDEXES (recommended for foreign keys / joins)
   ========================================================= */
CREATE INDEX `idx_invoice_cus_code` ON `invoice`(`cus_code`);
CREATE INDEX `idx_product_v_code`   ON `product`(`v_code`);
CREATE INDEX `idx_line_p_code`      ON `line`(`p_code`);

/* =========================================================
   4) SAMPLE DATA INSERTS
   Keep the order: parent tables first, then children.
   ========================================================= */

-- CUSTOMER
INSERT INTO `customer`
(`cus_code`,`cus_lname`,`cus_fname`,`cus_initial`,`cus_areacode`,`cus_phone`,`cus_balance`)
VALUES
(1001,'Khan','Ayesha','A','051','555-0101',1200.00),
(1002,'Ali','Hassan','H','042','555-0102', 250.50),
(1003,'Smith','John','J','615','555-0103',   0.00),
(1004,'Garcia','Maria','M','904','555-0104',  75.25);

-- VENDOR
INSERT INTO `vendor`
(`v_code`,`v_name`,`v_contact`,`v_areacode`,`v_phone`,`v_state`,`v_order`)
VALUES
(21225,'Bryson, Inc.','Smithson','615','223-3234','TN','Y'),
(21226,'SuperLoo, Inc.','Flushing','904','215-8995','FL','N'),
(23119,'Randsets Ltd.','Anderson','901','678-3998','GA','N'),
(25595,'Rubicon Systems','Orton','904','456-0092','FL','Y');

-- PRODUCT (each v_code must exist in vendor)
INSERT INTO `product`
(`p_code`,`p_descript`,`p_indate`,`p_qoh`,`p_min`,`p_price`,`p_discount`,`v_code`)
VALUES
('11QER/31','Power painter, 15 psi., 3-nozzle','2017-11-03',  8,  5,109.99,0.00,25595),
('13-Q2/P2','7.25-in. pwr. saw blade','2017-12-13',        32, 15, 14.99,0.05,23119),
('23109-HB','Claw hammer','2018-01-20',                    23, 10,  9.95,0.10,21225),
('SM-18277','1.25-in. metal screw, 25','2018-03-01',      172, 75,  6.99,0.00,21226);

-- INVOICE (each cus_code must exist in customer)
INSERT INTO `invoice`
(`inv_number`,`cus_code`,`inv_date`)
VALUES
(90001,1001,'2025-01-05'),
(90002,1002,'2025-01-06'),
(90003,1001,'2025-01-10'),
(90004,1004,'2025-01-12');

-- LINE (each inv_number must exist in invoice; each p_code must exist in product)
INSERT INTO `line`
(`inv_number`,`line_number`,`p_code`,`line_units`,`line_price`)
VALUES
(90001,1,'11QER/31', 1,109.99),
(90001,2,'23109-HB', 2,  9.95),
(90002,1,'SM-18277', 5,  6.99),
(90003,1,'13-Q2/P2', 3, 14.99),
(90004,1,'23109-HB', 1,  9.95);

COMMIT;

-- Quick sanity checks (optional):
-- SELECT * FROM customer;
-- SELECT * FROM vendor;
-- SELECT * FROM product;
-- SELECT * FROM invoice;
-- SELECT * FROM line;
