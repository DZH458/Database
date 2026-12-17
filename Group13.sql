-- GROUP 13 - DATABASES 1CWK100 - FULL SUBMISSION SQL SCRIPT
-- MySQL 8.0.46
-- Group members: Shaocheng Xin 21909407; Yufei Hu 21909436; Ziqian Zhao 21909483; Cheng Wei 21909421; Ziheng Dai 21909417; Yitong Tang 21909459
-- Single compiled script: DROP/CREATE, table definitions and views, INSERTs, SELECTs, then all 42 Part 3 queries.
-- Execution tested successfully on MySQL 8.0.46.
-- DDL, constraints and views: Cheng Wei (MMU ID 21909421)
-- INSERT data and SELECT-all evidence: Ziheng Dai (MMU ID 21909417)
-- Query sections: S1 Shaocheng Xin (21909407); S2 Cheng Wei (21909421); S3 Yitong Tang (21909459);
--   S4 Yufei Hu (21909436); S5 Ziheng Dai (21909417); S6 Ziqian Zhao (21909483).

DROP DATABASE IF EXISTS Group13;
CREATE DATABASE Group13 CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE Group13;
SET NAMES utf8mb4;


CREATE TABLE Contact (
  ContactID INT NOT NULL,
  Email VARCHAR(100) NOT NULL,
  Telephone VARCHAR(30),
  Address VARCHAR(200),
  PostCode VARCHAR(20),
  PRIMARY KEY (ContactID),
  CONSTRAINT uq_contact_email UNIQUE (Email)
) ENGINE=InnoDB;

CREATE TABLE Customer (
  CustomerID INT NOT NULL,
  ContactID INT NOT NULL,
  FirstName VARCHAR(50) NOT NULL,
  LastName VARCHAR(50) NOT NULL,
  PRIMARY KEY (CustomerID),
  CONSTRAINT uq_customer_contact UNIQUE (ContactID),
  CONSTRAINT fk_customer_contact FOREIGN KEY (ContactID) REFERENCES Contact(ContactID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Supplier (
  SupplierID INT NOT NULL,
  ContactID INT NOT NULL,
  SupplierName VARCHAR(100) NOT NULL,
  PRIMARY KEY (SupplierID),
  CONSTRAINT uq_supplier_contact UNIQUE (ContactID),
  CONSTRAINT fk_supplier_contact FOREIGN KEY (ContactID) REFERENCES Contact(ContactID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Dealer (
  DealerID INT NOT NULL,
  ContactID INT NOT NULL,
  DealerName VARCHAR(100) NOT NULL,
  PRIMARY KEY (DealerID),
  CONSTRAINT uq_dealer_contact UNIQUE (ContactID),
  CONSTRAINT fk_dealer_contact FOREIGN KEY (ContactID) REFERENCES Contact(ContactID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE Manufacturer (
  ManufacturerID INT NOT NULL,
  SupplierID INT NOT NULL,
  PRIMARY KEY (ManufacturerID),
  CONSTRAINT uq_manufacturer_supplier UNIQUE (SupplierID),
  CONSTRAINT fk_manufacturer_supplier FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE PriceRule (
  ClassAndSize VARCHAR(20) NOT NULL,
  BoatClass VARCHAR(20) NOT NULL,
  BoatSize VARCHAR(20) NOT NULL,
  FullDayPrice DECIMAL(8,2) NOT NULL,
  HalfDayPrice DECIMAL(8,2) NOT NULL,
  PRIMARY KEY (ClassAndSize),
  CONSTRAINT uq_pricerule_class_size UNIQUE (BoatClass, BoatSize),
  CONSTRAINT chk_pricerule_class CHECK (BoatClass IN ('Sailboat','Motorboat','Rowboat')),
  CONSTRAINT chk_pricerule_size CHECK (BoatSize IN ('Very Large','Large','Standard','Small')),
  CONSTRAINT chk_pricerule_prices CHECK (FullDayPrice >= 0 AND HalfDayPrice >= 0)
) ENGINE=InnoDB;

CREATE TABLE Boat (
  BoatNumber INT NOT NULL,
  ManufacturerID INT NOT NULL,
  ClassAndSize VARCHAR(20) NOT NULL,
  Model VARCHAR(100) NOT NULL,
  PurchaseDate DATE,
  PurchasePrice DECIMAL(8,2),
  LastServiceDate DATE,
  PRIMARY KEY (BoatNumber),
  CONSTRAINT fk_boat_manufacturer FOREIGN KEY (ManufacturerID) REFERENCES Manufacturer(ManufacturerID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_boat_price_rule FOREIGN KEY (ClassAndSize) REFERENCES PriceRule(ClassAndSize)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_boat_price CHECK (PurchasePrice IS NULL OR PurchasePrice >= 0)
) ENGINE=InnoDB;

CREATE TABLE BoatSale (
  BoatNumber INT NOT NULL,
  DealerID INT,
  SaleDate DATE,
  SalePrice DECIMAL(8,2),
  PRIMARY KEY (BoatNumber),
  CONSTRAINT fk_boatsale_boat FOREIGN KEY (BoatNumber) REFERENCES Boat(BoatNumber)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_boatsale_dealer FOREIGN KEY (DealerID) REFERENCES Dealer(DealerID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT chk_boatsale_price CHECK (SalePrice IS NULL OR SalePrice >= 0)
) ENGINE=InnoDB;

CREATE TABLE Rent (
  RentNumber INT NOT NULL,
  CustomerID INT NOT NULL,
  ClassAndSize VARCHAR(20) NOT NULL,
  BoatNumber INT,
  RentDate DATE NOT NULL,
  Days DECIMAL(4,1) NOT NULL,
  RentPeriod VARCHAR(20) GENERATED ALWAYS AS (
    CASE WHEN Days < 1 THEN 'Half Day'
         WHEN Days = 1 THEN 'Full Day'
         ELSE CONCAT(FORMAT(Days,0),' Day') END
  ) STORED,
  DueDate DATE,
  PickedUpAt DATE,
  ActualDate DATE,
  HirePrice DECIMAL(8,2) NOT NULL,
  AmountPaid DECIMAL(8,2) NOT NULL DEFAULT 0,
  Paid BOOLEAN NOT NULL DEFAULT FALSE,
  PaidAt DATE,
  PRIMARY KEY (RentNumber),
  CONSTRAINT fk_rent_customer FOREIGN KEY (CustomerID) REFERENCES Customer(CustomerID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_rent_price_rule FOREIGN KEY (ClassAndSize) REFERENCES PriceRule(ClassAndSize)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_rent_boat FOREIGN KEY (BoatNumber) REFERENCES Boat(BoatNumber)
    ON UPDATE RESTRICT ON DELETE RESTRICT,
  CONSTRAINT chk_rent_days CHECK (Days > 0),
  CONSTRAINT chk_rent_amounts CHECK (HirePrice >= 0 AND AmountPaid >= 0),
  CONSTRAINT chk_rent_due CHECK (DueDate IS NULL OR DueDate >= RentDate),
  CONSTRAINT chk_rent_return CHECK (ActualDate IS NULL OR PickedUpAt IS NOT NULL),
  CONSTRAINT chk_rent_boat_pickup CHECK (BoatNumber IS NULL OR PickedUpAt IS NOT NULL)
) ENGINE=InnoDB;

CREATE TABLE Part (
  PartNo INT NOT NULL,
  ManufacturerID INT NOT NULL,
  AltSupplierID INT,
  PartName VARCHAR(100) NOT NULL,
  Description VARCHAR(200),
  StockQty INT NOT NULL DEFAULT 0,
  ReorderLevel INT NOT NULL,
  PRIMARY KEY (PartNo),
  CONSTRAINT fk_part_manufacturer FOREIGN KEY (ManufacturerID) REFERENCES Manufacturer(ManufacturerID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_part_alt_supplier FOREIGN KEY (AltSupplierID) REFERENCES Supplier(SupplierID)
    ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT chk_part_stock CHECK (StockQty >= 0 AND ReorderLevel >= 0)
) ENGINE=InnoDB;

CREATE TABLE PurchaseOrder (
  OrderNo INT NOT NULL,
  SupplierID INT NOT NULL,
  OrderDate DATE,
  OrderStatus VARCHAR(20) NOT NULL DEFAULT 'Open',
  PRIMARY KEY (OrderNo),
  CONSTRAINT fk_po_supplier FOREIGN KEY (SupplierID) REFERENCES Supplier(SupplierID)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_po_status CHECK (OrderStatus IN ('Open','Part Received','Received'))
) ENGINE=InnoDB;

CREATE TABLE Delivery (
  OrderNo INT NOT NULL,
  DeliveryNo INT NOT NULL,
  ReceivedDate DATE,
  SupplierDeliveryRef VARCHAR(50),
  PRIMARY KEY (OrderNo, DeliveryNo),
  CONSTRAINT fk_delivery_po FOREIGN KEY (OrderNo) REFERENCES PurchaseOrder(OrderNo)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE OrderLine (
  OrderNo INT NOT NULL,
  LineNo INT NOT NULL,
  PartNo INT NOT NULL,
  QtyOrdered INT NOT NULL,
  UnitCost DECIMAL(8,2) NOT NULL,
  PRIMARY KEY (OrderNo, LineNo),
  CONSTRAINT fk_orderline_po FOREIGN KEY (OrderNo) REFERENCES PurchaseOrder(OrderNo)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_orderline_part FOREIGN KEY (PartNo) REFERENCES Part(PartNo)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_orderline_qty CHECK (QtyOrdered > 0),
  CONSTRAINT chk_orderline_cost CHECK (UnitCost >= 0)
) ENGINE=InnoDB;

CREATE TABLE DeliveryLine (
  OrderNo INT NOT NULL,
  DeliveryNo INT NOT NULL,
  LineNo INT NOT NULL,
  QtyDelivered INT NOT NULL,
  PRIMARY KEY (OrderNo, DeliveryNo, LineNo),
  CONSTRAINT fk_deliveryline_delivery FOREIGN KEY (OrderNo, DeliveryNo)
    REFERENCES Delivery(OrderNo, DeliveryNo) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_deliveryline_orderline FOREIGN KEY (OrderNo, LineNo)
    REFERENCES OrderLine(OrderNo, LineNo) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_deliveryline_qty CHECK (QtyDelivered > 0)
) ENGINE=InnoDB;

CREATE TABLE Maintenance (
  BoatNumber INT NOT NULL,
  RefNo INT NOT NULL,
  JobType VARCHAR(20) NOT NULL,
  FaultDetails VARCHAR(200),
  FaultDate DATE,
  UnavailableFrom DATE,
  ActionTaken VARCHAR(200),
  ActionDate DATE,
  Priority INT NOT NULL DEFAULT 2,
  PRIMARY KEY (BoatNumber, RefNo),
  CONSTRAINT fk_maintenance_boat FOREIGN KEY (BoatNumber) REFERENCES Boat(BoatNumber)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_maintenance_priority CHECK (Priority BETWEEN 1 AND 3)
) ENGINE=InnoDB;

CREATE TABLE PartUsage (
  BoatNumber INT NOT NULL,
  RefNo INT NOT NULL,
  PartNo INT NOT NULL,
  QtyUsed INT NOT NULL,
  PRIMARY KEY (BoatNumber, RefNo, PartNo),
  CONSTRAINT fk_partusage_maintenance FOREIGN KEY (BoatNumber, RefNo)
    REFERENCES Maintenance(BoatNumber, RefNo) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_partusage_part FOREIGN KEY (PartNo) REFERENCES Part(PartNo)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_partusage_qty CHECK (QtyUsed > 0)
) ENGINE=InnoDB;

CREATE OR REPLACE VIEW ReservationView AS
SELECT r.RentNumber AS ReservationID, r.CustomerID, r.RentDate AS `Rental Date`,
       r.ClassAndSize, p.BoatClass, p.BoatSize, r.BoatNumber, r.PickedUpAt,
       r.ActualDate, r.Days, r.RentPeriod, r.HirePrice, r.AmountPaid, r.Paid
FROM Rent r
JOIN PriceRule p ON p.ClassAndSize = r.ClassAndSize;

CREATE OR REPLACE VIEW PurchaseOrderStatusView AS
SELECT po.OrderNo, po.SupplierID, po.OrderDate,
       CASE
         WHEN SUM(COALESCE(ol.QtyOrdered,0)) = 0 THEN 'Open'
         WHEN SUM(COALESCE(ol.QtyOrdered,0)) <= SUM(COALESCE(rec.QtyReceived,0)) THEN 'Received'
         WHEN SUM(COALESCE(rec.QtyReceived,0)) > 0 THEN 'Part Received'
         ELSE 'Open'
       END AS OrderStatus
FROM PurchaseOrder po
LEFT JOIN OrderLine ol ON ol.OrderNo = po.OrderNo
LEFT JOIN (
  SELECT OrderNo, LineNo, SUM(QtyDelivered) AS QtyReceived
  FROM DeliveryLine GROUP BY OrderNo, LineNo
) rec ON rec.OrderNo = ol.OrderNo AND rec.LineNo = ol.LineNo
GROUP BY po.OrderNo, po.SupplierID, po.OrderDate;

-- INSERT data: Ziheng Dai (MMU ID 21909417)
INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(1, 'dbroes1d@who.int', '07174826351', '9 Oak Street, Liverpool', 'L1 1AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(2, 'scargr1c@imgur.com', '03260476982', '886 Northport Parkway, Liverpool', 'L2 2BB');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(3, 'sgadson1b@ucoz.com', '04924556740', '95 Putney Road, Liverpool', 'L3 3CC');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(4, 'minitabc@imgur.com', '07795213673', '6 Amoth Court, Warrington', 'WA1 1DD');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(5, 'nelliegreen12@patch.com', '03816078215', '40 Graceland Crossing, Liverpool', 'L4 4EE');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(6, 'hmarsters@netlog.com', '07075576685', '2 Almo Trail, Liverpool', 'L5 5FF');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(7, 'OsAspinell@digg.com', '09931348133', '64 Jackson Road, Liverpool', 'L6 6GG');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(8, 'FloBar@dirtg.com', '07315082134', '40 Magdeline Lane, Warrington', 'WA2 2HH');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(9, 'canditum15@bloomberg.com', '016398246574', '1 Farragut Parkway, Liverpool', 'L7 7II');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(10, 'clairBav@sprog.it', '06245985897', '87 Toban Drive, Liverpool', 'L8 8JJ');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(11, 'dvannoort0@salon.com', '07574137463', '77 A828, Appin', 'PA34 5AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(12, 'JoesJunk@zdnet.com', '07365534221', '15 Back Lane, Buxton', 'SK17 6AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(13, 'hkubera2@who.int', '07874051869', '4 Finedon House, Marine Parade, Littlestone', 'TN28 8AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(14, 'eiacomettii3@admin.ch', '07880072148', '9 Hartlands, Onslow Road, Newent', 'GL18 1AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(15, 'apate4@gnu.org', '07822040557', '07610 Arizona Alley', 'L9 9AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(16, 'klegge5@reference.com', '07380018233', '1076 Evesham Road, Astwood Bank', 'B96 6AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(17, 'mhinkens6@smh.com.au', '07978390430', '53 Balby Road, Balby', 'DN4 0AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(18, 'imacallaster7@blogspot.com', '07893419552', '1910 Farwell Plaza', 'L10 0AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(19, 'lskeeles8@goo.gl', '07532931207', '57 Great Russell Street, London', 'WC1B 3AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(20, 'sdrogan9@dropbox.com', '07417098738', '75 Thomas Parsons Square, Ely', 'CB7 4AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(21, 'admin@superboat.co.uk', '01772459666', 'Unit 7 Centurion Court, Leyland', 'PR25 3UO');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(22, 'admin@explorerboats.co.uk', '01704807654', 'Meadow Lane, Burscough', 'L40 4AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(23, 'admin@northwichboats.co.uk', '01270160160', 'Unit 1 Kings Lock Boatyard, Booth Lane, Middlewich', 'CW10 9AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(24, 'admin@collingwoodboats.co.uk', '01513742985', '29 Townsend Street', 'M1 1AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(25, 'admin@eltonmossboats.co.uk', '01270760160', 'Unit 4 Kings Lock Boatyard, Booth Lane, Middlewich', 'CW10 9BB');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(26, 'admin@aintreeboats.co.uk', '01515239000', 'Brookfield Drive, Liverpool', 'L3 0AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(27, 'admin@braidbarboats.co.uk', '01625873471', 'Lord Vernons Wharf, Lyme Road Higher, Poynton', 'SK12 1AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(28, 'admin@bourneboats.co.uk', '01785714692', 'Teddesley Road, Penkridge', 'ST19 5AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(29, 'admin@stokeboats.co.uk', '01782813831', 'Longport Wharf, Station Street, Stoke-on-Trent', 'ST1 1AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(30, 'admin@mgmboats.co.uk', '01162640009', '27 Mill Lane, Leicester', 'LE1 1AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(31, 'jterry@example.com', '020177222', '54 Posh Row, Chelsea', 'SE10 1NH');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(32, 'jbieber@example.com', '016775641', '21 Grimshaw Lane, LA', 'LABC564');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(33, 'dhockney@example.com', '015432641', '21 Boss Street, Newcastle', 'N1 1XY');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(34, 'dblaine@example.com', '015432641', '21 Boss Street, Newcastle', 'N1 1XY');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(35, 'ava.bennett@example.com', '01171234567', '12 Harbour Street, Bristol', 'BS1 4AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(36, 'northshore@example.com', '01915550101', '3 Quayside, Newcastle', 'NE1 3AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(37, 'baywatchsales@example.com', '012025550102', '8 Poole Road, Bournemouth', 'BH1 2AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(38, 'solentyachts@example.com', '023805550103', '20 Ocean Way, Southampton', 'SO14 3AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(39, 'celticboats@example.com', '029205550104', '5 Harbour Drive, Cardiff', 'CF10 4AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(40, 'westcountrymarine@example.com', '013925550105', '12 Marina Walk, Exeter', 'EX2 4AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(41, 'pennineboats@example.com', '01615550111', 'Unit 2, Mill Street, Manchester', 'M1 2AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(42, 'merseymarine@example.com', '01515550112', '14 Dock Road, Liverpool', 'L3 4AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(43, 'severnboats@example.com', '01905550113', '7 Riverside, Worcester', 'WR1 2AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(44, 'trentmarine@example.com', '01155550114', '22 Wharf Lane, Nottingham', 'NG1 1AA');

INSERT INTO Contact (ContactID, Email, Telephone, Address, PostCode) VALUES
(45, 'tyneboats@example.com', '01915550115', '6 Quay Street, Newcastle', 'NE1 4AA');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(1, 1, 'Dion', 'Brodnecke');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(2, 2, 'Scarlett', 'Galley');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(3, 3, 'Sissy', 'Gadson');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(4, 4, 'Tabby', 'Minichi');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(5, 5, 'Nellie', 'Greenmon');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(6, 6, 'Hanny', 'Marsters');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(7, 7, 'Oswell', 'Aspinell');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(8, 8, 'Florance', 'Baston');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(9, 9, 'Candice', 'Tumilson');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(10, 10, 'Clair', 'Bavin');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(11, 31, 'John', 'Terry');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(12, 32, 'Justin', 'Bieber');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(13, 33, 'David', 'Hockney');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(14, 34, 'David', 'Blaine');

INSERT INTO Customer (CustomerID, ContactID, FirstName, LastName) VALUES
(15, 35, 'Ava', 'Bennett');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(1, 21, 'SuperBoat');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(2, 22, 'Explorer Boats UK');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(3, 23, 'The Northwich Boat Company');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(4, 24, 'Collingwood Boat Builders');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(5, 25, 'Elton Moss Boat Builders');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(6, 26, 'Aintree Boat Company Ltd');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(7, 27, 'Braidbar Boats Ltd');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(8, 28, 'Bourne Boat Builders Ltd');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(9, 29, 'Stoke on Trent Boat Building Co Ltd');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(10, 30, 'MGM Boats Narrowboat Builders');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(11, 41, 'Pennine Boatworks');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(12, 42, 'Mersey Marine');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(13, 43, 'Severn Boat Co');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(14, 44, 'Trent Marine');

INSERT INTO Supplier (SupplierID, ContactID, SupplierName) VALUES
(15, 45, 'Tyne Boatworks');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(1, 11, 'Dalis Vannoort');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(2, 12, 'Joe''s Junk');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(3, 13, 'Hoebart Kubera');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(4, 14, 'Eva Iacomettii');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(5, 15, 'Alley Pate');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(6, 16, 'Korrie Legge');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(7, 17, 'Minne Hinkens');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(8, 18, 'Inigo MacAllaster');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(9, 19, 'Linell Skeeles');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(10, 20, 'Sioux Drogan');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(11, 36, 'Northshore Marine');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(12, 37, 'Baywatch Boat Sales');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(13, 38, 'Solent Yachts');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(14, 39, 'Celtic Boat Traders');

INSERT INTO Dealer (DealerID, ContactID, DealerName) VALUES
(15, 40, 'WestCountry Marine');

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(1, 1);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(2, 2);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(3, 3);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(4, 4);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(5, 5);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(6, 6);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(7, 7);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(8, 8);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(9, 9);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(10, 10);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(11, 11);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(12, 12);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(13, 13);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(14, 14);

INSERT INTO Manufacturer (ManufacturerID, SupplierID) VALUES
(15, 15);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('VLrg_SBoat', 'Sailboat', 'Very Large', 240, 170);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Lrg_SBoat', 'Sailboat', 'Large', 180, 120);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Std_SBoat', 'Sailboat', 'Standard', 160, 100);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Sml_SBoat', 'Sailboat', 'Small', 140, 90);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('VLrg_MBoat', 'Motorboat', 'Very Large', 280, 175);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Lrg_MBoat', 'Motorboat', 'Large', 240, 150);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Std_MBoat', 'Motorboat', 'Standard', 200, 125);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Sml_MBoat', 'Motorboat', 'Small', 170, 110);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('VLrg_RBoat', 'Rowboat', 'Very Large', 160, 100);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Lrg_RBoat', 'Rowboat', 'Large', 140, 90);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Std_RBoat', 'Rowboat', 'Standard', 120, 80);

INSERT INTO PriceRule (ClassAndSize, BoatClass, BoatSize, FullDayPrice, HalfDayPrice) VALUES
('Sml_RBoat', 'Rowboat', 'Small', 110, 70);

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(1, 1, 'Std_MBoat', 'Explorer', '2010-11-22', 3910, '2020-10-22');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(2, 2, 'VLrg_SBoat', 'TurboSail', '2009-10-12', 3840, '2019-10-08');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(3, 2, 'Lrg_SBoat', 'MasterSail', '2015-10-12', 3240, '2020-10-12');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(4, 3, 'Sml_SBoat', 'SmallSailor', '2015-11-12', 2040, '2020-10-14');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(5, 3, 'Sml_SBoat', 'SmallSailor', '2015-11-12', 2040, '2020-10-13');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(6, 5, 'Lrg_MBoat', 'Grande', '2015-01-14', 5440, '2020-10-15');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(7, 5, 'Lrg_MBoat', 'Grande', '2015-01-14', 5440, '2020-09-13');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(8, 2, 'Std_MBoat', 'Turbo Mid', '2015-01-14', 5440, '2020-09-13');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(9, 3, 'Lrg_RBoat', 'RowStream', '2015-01-12', 440, '2020-08-10');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(10, 4, 'Std_RBoat', 'RowerX', '2015-01-12', 320, '2020-09-22');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(11, 1, 'Lrg_SBoat', 'Explorer', '2016-01-10', 3320, '2020-03-03');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(12, 1, 'Std_SBoat', 'Navigator', '2016-01-10', 3320, '2020-04-03');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(13, 2, 'Std_MBoat', 'Turbo Mid', '2018-02-14', 4440, '2020-09-14');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(14, 2, 'Std_MBoat', 'Turbo Mid', '2018-02-14', 4440, '2020-09-13');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(15, 7, 'Lrg_MBoat', 'MasterBlaster', '2018-01-14', 5440, '2019-10-14');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(16, 8, 'Sml_RBoat', 'HappyRower', '2018-01-10', 340, '2020-10-02');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(17, 8, 'Sml_RBoat', 'HappyRower', '2018-01-10', 340, '2020-10-02');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(18, 3, 'VLrg_RBoat', 'Streamer', '2017-01-09', 640, '2020-10-07');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(19, 4, 'VLrg_RBoat', 'Great Row', '2019-01-19', 650, '2020-09-12');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(20, 7, 'VLrg_MBoat', 'SuperBlaster', '2018-01-14', 7440, '2020-08-07');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(21, 6, 'Std_RBoat', 'Lizard', '2017-01-09', 340, '2020-10-04');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(22, 5, 'Lrg_MBoat', 'Grande', '2018-02-14', 5440, '2020-09-13');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(23, 2, 'Lrg_SBoat', 'MasterSail', '2015-10-12', 3240, '2020-01-27');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(24, 11, 'Std_MBoat', 'BayCruiser', '2010-03-12', 3950, '2020-09-12');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(25, 12, 'Lrg_SBoat', 'SeaSprint', '2009-01-10', 3350, '2020-03-05');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(26, 13, 'VLrg_RBoat', 'RiverKing', '2012-01-14', 640, '2020-08-20');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(27, 14, 'Sml_MBoat', 'PocketPilot', '2011-04-14', 1600, '2020-09-15');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(28, 15, 'Std_RBoat', 'RiverRunner', '2013-01-10', 350, '2020-09-22');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(29, 11, 'Std_MBoat', 'HarbourLight', '2017-05-15', 4650, '2020-09-10');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(30, 12, 'Lrg_SBoat', 'WindDancer', '2018-02-14', 5200, '2020-09-12');

INSERT INTO Boat (BoatNumber, ManufacturerID, ClassAndSize, Model, PurchaseDate, PurchasePrice, LastServiceDate) VALUES
(31, 11, 'Std_MBoat', 'MorningStar', '2019-04-12', 4800, '2020-09-20');

INSERT INTO BoatSale (BoatNumber, DealerID, SaleDate, SalePrice) VALUES
(1, 2, '2020-01-02', 1500);

INSERT INTO BoatSale (BoatNumber, DealerID, SaleDate, SalePrice) VALUES
(2, 2, '2019-10-10', 1600);

INSERT INTO BoatSale (BoatNumber, DealerID, SaleDate, SalePrice) VALUES
(24, 11, '2020-02-14', 2100);

INSERT INTO BoatSale (BoatNumber, DealerID, SaleDate, SalePrice) VALUES
(25, 12, '2020-03-18', 2400);

INSERT INTO BoatSale (BoatNumber, DealerID, SaleDate, SalePrice) VALUES
(26, 13, '2020-10-12', 480);

INSERT INTO BoatSale (BoatNumber, DealerID, SaleDate, SalePrice) VALUES
(27, 14, '2020-09-30', 1100);

INSERT INTO BoatSale (BoatNumber, DealerID, SaleDate, SalePrice) VALUES
(28, 15, '2020-10-05', 180);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5344, 1, 'Lrg_RBoat', 9, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 280.0, 280.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5345, 2, 'Sml_RBoat', 16, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 220.0, 220.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5347, 9, 'Lrg_MBoat', 7, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 240.0, 240.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5346, 4, 'Lrg_MBoat', 6, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 240.0, 240.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5349, 7, 'Lrg_RBoat', 9, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 140.0, 140.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5348, 6, 'Lrg_MBoat', 15, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 240.0, 240.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5350, 2, 'Lrg_SBoat', 9, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 180.0, 180.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5352, 5, 'Sml_RBoat', 16, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 110.0, 110.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5353, 5, 'Sml_RBoat', 17, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 110.0, 110.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5354, 9, 'Std_MBoat', 14, '2020-10-20', 2, '2020-10-21', '2020-10-20', '2020-10-21', 400.0, 400.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5351, 2, 'Lrg_SBoat', 11, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 180.0, 0.0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5364, 8, 'Sml_SBoat', 4, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 110.0, 110.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5355, 9, 'Std_MBoat', 13, '2020-10-20', 2, '2020-10-21', '2020-10-20', '2020-10-21', 400.0, 400.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5356, 1, 'Std_MBoat', 8, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 200.0, 200.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5357, 6, 'Std_MBoat', 1, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 200.0, 200.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5358, 7, 'Std_RBoat', 10, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 120.0, 120.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5366, 10, 'Std_RBoat', 21, '2020-10-20', 0.5, '2020-10-20', '2020-10-20', '2020-10-20', 80.0, 80.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5360, 4, 'VLrg_MBoat', 20, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 280.0, 280.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5361, 8, 'VLrg_SBoat', 2, '2020-10-20', 1, '2020-10-20', '2020-10-20', '2020-10-20', 240.0, 240.0, 1, '2020-10-20');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5359, 10, 'Std_SBoat', NULL, '2020-10-20', 1, '2020-10-20', NULL, NULL, 160.0, 0.0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5362, 3, 'VLrg_RBoat', NULL, '2020-10-20', 1, '2020-10-20', NULL, NULL, 100.0, 0.0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5365, 3, 'Std_RBoat', NULL, '2020-10-20', 1, '2020-10-20', NULL, NULL, 120.0, 0.0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5363, 3, 'VLrg_RBoat', NULL, '2020-10-20', 1, '2020-10-20', NULL, NULL, 100.0, 0.0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5342, 1, 'Lrg_SBoat', 16, '2020-04-27', 1, '2020-04-27', '2020-04-27', '2020-04-27', 180.0, 180.0, 1, '2020-04-27');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5341, 4, 'Lrg_MBoat', 6, '2019-10-20', 1, '2019-10-20', '2019-10-20', NULL, 240.0, 0.0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(5343, 2, 'Lrg_MBoat', 6, '2019-12-09', 1, '2019-12-09', '2019-12-09', NULL, 240.0, 240.0, 1, '2019-12-09');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(4734, 11, 'Std_MBoat', 1, '2019-05-02', 0.5, '2019-05-02', '2019-05-02', '2019-05-02', 180, 180, 1, '2019-05-02');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(4745, 12, 'Std_MBoat', 1, '2019-05-03', 0.5, '2019-05-03', '2019-05-03', '2019-05-03', 170, 170, 1, '2019-05-03');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(4812, 13, 'Std_MBoat', 1, '2019-05-04', 2, '2019-05-05', '2019-05-04', '2019-05-06', 240, 240, 1, '2019-05-04');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(4875, 14, 'Std_MBoat', 1, '2019-05-06', 1, '2019-05-06', '2019-05-06', '2019-05-06', 240, 240, 1, '2019-05-06');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6001, 2, 'Lrg_MBoat', 7, '2019-06-15', 1, '2019-06-15', '2019-06-15', '2019-06-15', 240, 240, 1, '2019-06-15');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6002, 4, 'Lrg_RBoat', 9, '2019-07-10', 2, '2019-07-11', '2019-07-10', '2019-07-12', 280, 0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6003, 6, 'Std_MBoat', 8, '2019-10-10', 1, '2019-10-10', '2019-10-10', '2019-10-11', 200, 0, 0, NULL);

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6004, 8, 'Sml_SBoat', 5, '2020-03-05', 1, '2020-03-05', '2020-03-05', '2020-03-05', 110, 110, 1, '2020-03-05');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6005, 10, 'Std_RBoat', 21, '2020-09-15', 1, '2020-09-15', '2020-09-15', '2020-09-15', 120, 120, 1, '2020-09-15');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6006, 1, 'Std_MBoat', 14, '2020-10-01', 1, '2020-10-01', '2020-10-01', '2020-10-01', 200, 200, 1, '2020-10-01');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6007, 3, 'Sml_SBoat', 4, '2020-10-08', 1, '2020-10-08', '2020-10-08', '2020-10-08', 110, 110, 1, '2020-10-08');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6008, 5, 'VLrg_MBoat', 20, '2020-10-14', 1, '2020-10-14', '2020-10-14', '2020-10-14', 280, 280, 1, '2020-10-14');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6009, 7, 'Lrg_RBoat', 9, '2020-10-18', 1, '2020-10-18', '2020-10-18', '2020-10-18', 140, 140, 1, '2020-10-18');

INSERT INTO Rent (RentNumber, CustomerID, ClassAndSize, BoatNumber, RentDate, Days, DueDate, PickedUpAt, ActualDate, HirePrice, AmountPaid, Paid, PaidAt) VALUES
(6010, 9, 'Lrg_MBoat', 22, '2020-10-19', 1, '2020-10-19', '2020-10-19', '2020-10-19', 240, 0, 0, NULL);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(1, 1, 11, 'Propeller', 'Three-blade aluminium propeller', 70, 20);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(2, 2, 12, 'Bilge Pump', 'Automatic 1100 gph bilge pump', 10, 10);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(3, 3, 13, 'Head Pump', 'Manual marine toilet pump', 20, 10);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(4, 4, 14, 'Cutless Bearing', 'Water-lubricated rubber bearing', 10, 5);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(5, 5, 15, 'Oil Filter', 'Spin-on marine oil filter', 100, 20);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(6, 6, NULL, 'Fuel Filter', 'Primary fuel filter', 80, 20);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(7, 7, 11, 'Impeller', 'Water pump impeller', 40, 10);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(8, 8, 12, 'Sacrificial Anode', 'Zinc hull anode', 15, 5);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(9, 9, 13, 'Marine Paint', 'Antifouling paint 2.5 L', 25, 10);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(10, 10, 14, 'Deck Cleat', 'Stainless steel mooring cleat', 20, 8);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(11, 11, 15, 'Hull Cleaning Kit', 'Hull cleaning and polish kit', 60, 15);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(12, 12, NULL, 'Mooring Rope', 'Braided polyester mooring rope', 30, 10);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(13, 13, 14, 'Anchor', 'Galvanised Danforth anchor', 12, 4);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(14, 14, 15, 'Life Jacket', 'Adult buoyancy aid', 25, 10);

INSERT INTO Part (PartNo, ManufacturerID, AltSupplierID, PartName, Description, StockQty, ReorderLevel) VALUES
(15, 15, 11, 'Battery Isolator', '12V battery isolator switch', 100, 20);

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1001, 1, '2020-01-05', 'Part Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1002, 2, '2020-02-10', 'Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1003, 3, '2020-03-15', 'Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1004, 11, '2020-04-20', 'Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1005, 12, '2020-05-25', 'Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1006, 13, '2020-06-30', 'Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1007, 14, '2020-07-05', 'Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1008, 15, '2020-08-10', 'Received');

INSERT INTO PurchaseOrder (OrderNo, SupplierID, OrderDate, OrderStatus) VALUES
(1009, 9, '2020-09-01', 'Open');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1001, 1, '2020-01-15', 'SDR-1001A');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1001, 2, '2020-01-25', 'SDR-1001B');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1002, 1, '2020-02-20', 'SDR-1002A');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1003, 1, '2020-03-25', 'SDR-1003A');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1004, 1, '2020-04-30', 'SDR-1004A');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1004, 2, '2020-05-10', 'SDR-1004B');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1005, 1, '2020-05-30', 'SDR-1005A');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1006, 1, '2020-07-02', 'SDR-1006A');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1007, 1, '2020-07-15', 'SDR-1007A');

INSERT INTO Delivery (OrderNo, DeliveryNo, ReceivedDate, SupplierDeliveryRef) VALUES
(1008, 1, '2020-08-20', 'SDR-1008A');

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1001, 1, 1, 50, 20);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1001, 2, 2, 30, 45);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1002, 1, 3, 20, 30);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1002, 2, 4, 10, 80);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1003, 1, 5, 100, 10);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1003, 2, 6, 80, 12);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1004, 1, 7, 40, 35);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1004, 2, 8, 15, 60);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1005, 1, 9, 25, 55);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1005, 2, 10, 20, 25);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1006, 1, 11, 60, 8);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1006, 2, 12, 30, 20);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1007, 1, 13, 12, 70);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1007, 2, 14, 25, 15);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1008, 1, 15, 100, 5);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1008, 2, 1, 20, 21);

INSERT INTO OrderLine (OrderNo, LineNo, PartNo, QtyOrdered, UnitCost) VALUES
(1009, 1, 11, 10, 8);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1001, 1, 1, 30);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1001, 2, 1, 20);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1001, 2, 2, 10);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1002, 1, 1, 20);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1002, 1, 2, 10);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1003, 1, 1, 100);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1003, 1, 2, 80);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1004, 1, 1, 20);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1004, 1, 2, 15);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1004, 2, 1, 20);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1005, 1, 1, 25);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1005, 1, 2, 20);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1006, 1, 1, 60);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1006, 1, 2, 30);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1007, 1, 1, 12);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1007, 1, 2, 25);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1008, 1, 1, 100);

INSERT INTO DeliveryLine (OrderNo, DeliveryNo, LineNo, QtyDelivered) VALUES
(1008, 1, 2, 20);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(1, 1, 'Repair', 'Chipped propeller', '2015-02-15', '2015-02-15', 'Replace Propeller', '2015-02-27', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(1, 2, 'Repair', 'Bilge pumps gone', '2015-07-10', '2015-07-10', 'New bilge pumps', '2015-08-27', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(1, 3, 'Repair', NULL, NULL, '2015-08-15', 'New head pumps', '2015-08-15', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(1, 4, 'Service', NULL, NULL, '2016-03-20', 'Normal Service', '2016-03-20', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(1, 5, 'Repair', 'Cutless bearing worn through', '2016-12-02', '2016-12-02', 'Fit new bearing', '2017-01-27', 1);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(2, 1, 'Repair', 'Propeller blade loose', '2019-07-07', '2019-07-08', 'Propeller replaced', '2019-07-09', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(2, 2, 'Service', NULL, NULL, '2019-10-08', 'Normal Service', '2019-10-08', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(3, 1, 'Repair', 'Propeller damaged', '2015-01-15', '2015-01-15', 'Propeller repaired', '2015-02-01', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(3, 2, 'Service', NULL, NULL, '2020-10-12', 'Normal Service', '2020-10-12', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(4, 1, 'Service', NULL, NULL, '2020-10-14', 'Normal Service', '2020-10-14', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(4, 2, 'Repair', 'Rudder cable worn', '2018-08-10', '2018-08-10', 'Replace rudder cable', '2018-08-15', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(5, 1, 'Service', NULL, NULL, '2020-10-13', 'Normal Service', '2020-10-13', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(5, 2, 'Service', NULL, NULL, '2019-06-01', 'Normal Service', '2019-06-01', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(6, 1, 'Service', NULL, NULL, '2020-10-15', 'Normal Service', '2020-10-15', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(6, 2, 'Repair', 'Fuel filter leak', '2018-09-10', '2018-09-10', 'Replace fuel filter', '2018-09-12', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(7, 1, 'Service', NULL, NULL, '2020-09-13', 'Normal Service', '2020-09-13', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(7, 2, 'Repair', 'Engine overheating', '2019-08-12', '2019-08-12', 'Replace impeller', '2019-08-13', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(8, 1, 'Service', NULL, NULL, '2020-09-13', 'Normal Service', '2020-09-13', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(9, 1, 'Service', NULL, NULL, '2020-08-10', 'Normal Service', '2020-08-10', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(10, 1, 'Service', NULL, NULL, '2020-09-22', 'Normal Service', '2020-09-22', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(11, 1, 'Service', NULL, NULL, '2020-03-03', 'Normal Service', '2020-03-03', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(11, 2, 'Repair', 'Mast rigging worn', '2018-07-10', '2018-07-10', 'Replace mast rigging', '2018-07-20', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(12, 1, 'Service', NULL, NULL, '2020-04-03', 'Normal Service', '2020-04-03', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(13, 1, 'Service', NULL, NULL, '2020-09-14', 'Normal Service', '2020-09-14', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(14, 1, 'Service', NULL, NULL, '2020-09-13', 'Normal Service', '2020-09-13', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(15, 1, 'Service', NULL, NULL, '2019-10-14', 'Normal Service', '2019-10-14', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(16, 1, 'Service', NULL, NULL, '2020-10-02', 'Normal Service', '2020-10-02', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(17, 1, 'Service', NULL, NULL, '2020-10-02', 'Normal Service', '2020-10-02', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(18, 1, 'Service', NULL, NULL, '2020-10-07', 'Normal Service', '2020-10-07', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(19, 1, 'Service', NULL, NULL, '2020-09-12', 'Normal Service', '2020-09-12', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(20, 1, 'Repair', 'Propeller damage', '2020-08-01', '2020-08-01', 'Replace propeller', '2020-08-05', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(21, 1, 'Service', NULL, NULL, '2020-10-04', 'Normal Service', '2020-10-04', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(22, 1, 'Service', NULL, NULL, '2020-09-13', 'Normal Service', '2020-09-13', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(23, 1, 'Service', NULL, NULL, '2020-01-27', 'Normal Service', '2020-01-27', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(23, 2, 'Repair', 'Sail batten broken', '2018-06-01', '2018-06-01', 'Replace sail batten', '2018-06-10', 2);

INSERT INTO Maintenance (BoatNumber, RefNo, JobType, FaultDetails, FaultDate, UnavailableFrom, ActionTaken, ActionDate, Priority) VALUES
(29, 1, 'Repair', 'Cooling hose leak', '2020-10-19', '2020-10-20', NULL, NULL, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(1, 1, 1, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(1, 2, 2, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(1, 3, 3, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(1, 5, 4, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(2, 1, 1, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(2, 2, 5, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(3, 1, 1, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(4, 2, 6, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(20, 1, 1, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(23, 2, 13, 2);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(29, 1, 7, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(6, 2, 6, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(11, 2, 12, 2);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(15, 1, 9, 1);

INSERT INTO PartUsage (BoatNumber, RefNo, PartNo, QtyUsed) VALUES
(3, 2, 5, 1);

-- =====================================================================
-- PART 2 (6) - SELECT all rows from every table
-- =====================================================================

SELECT * FROM Contact;
SELECT * FROM Customer;
SELECT * FROM Supplier;
SELECT * FROM Dealer;
SELECT * FROM Manufacturer;
SELECT * FROM PriceRule;
SELECT * FROM Boat;
SELECT * FROM BoatSale;
SELECT * FROM Rent;
SELECT * FROM Part;
SELECT * FROM PurchaseOrder;
SELECT * FROM Delivery;
SELECT * FROM OrderLine;
SELECT * FROM DeliveryLine;
SELECT * FROM Maintenance;
SELECT * FROM PartUsage;

-- GROUP 13 - DATABASES 1CWK100 - QUERY IMPLEMENTATION
-- MySQL 8.0.46
-- Group members: Shaocheng Xin 21909407; Cheng Wei 21909421; Yitong Tang 21909459; Yufei Hu 21909436; Ziheng Dai 21909417; Ziqian Zhao 21909483
-- Sections 3, 4 and 6 have five query choices for six members; S5 and S6 both answer Q3e/Q4e/Q6e. S6 uses independently written SQL variants.
USE Group13;

-- Query Q1a | Student Name: Shaocheng Xin | MMU ID: 21909407 | Section 1 | S1
-- Reservations for 20–21 October 2020
SELECT r.RentNumber AS `Reservation ID`,
       r.CustomerID AS `Customer ID`,
       r.RentDate AS `Rental Date`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE r.RentDate BETWEEN '2020-10-20' AND '2020-10-21'
ORDER BY r.CustomerID ASC, r.RentNumber ASC;

-- Query Q1b | Student Name: Cheng Wei | MMU ID: 21909421 | Section 1 | S2
-- Maintenance completed 28 Apr 2016 – 20 Oct 2020
SELECT m.BoatNumber AS `Boat ID`,
       m.FaultDate AS `Fault Date`,
       m.ActionDate AS `Maintenance Date`,
       m.FaultDetails AS `Fault Description`,
       m.ActionTaken AS `Maintenance Action`
FROM Maintenance m
WHERE m.ActionDate BETWEEN '2016-04-28' AND '2020-10-20'
ORDER BY m.ActionDate DESC, m.BoatNumber ASC, m.RefNo DESC;

-- Query Q1c | Student Name: Yitong Tang | MMU ID: 21909459 | Section 1 | S3
-- Unpaid reservations, 19–25 October 2020
SELECT r.RentNumber AS `Reservation ID`,
       r.CustomerID AS `Customer ID`,
       r.RentDate AS `Rental Date`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE r.RentDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND r.Paid = 0
ORDER BY r.CustomerID ASC, r.RentDate ASC;

-- Query Q1d | Student Name: Yufei Hu | MMU ID: 21909436 | Section 1 | S4
-- Reservations never picked up, 19–25 October 2020
SELECT r.RentNumber AS `Reservation ID`,
       r.CustomerID AS `Customer ID`,
       r.RentDate AS `Rental Date`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE r.RentDate BETWEEN '2020-10-19' AND '2020-10-25'
  AND r.PickedUpAt IS NULL
ORDER BY r.CustomerID ASC, r.RentDate ASC;

-- Query Q1e | Student Name: Ziheng Dai | MMU ID: 21909417 | Section 1 | S5
-- Unpaid rentals prior to 2020
SELECT r.RentNumber AS `Reservation ID`,
       r.CustomerID AS `Customer ID`,
       r.RentDate AS `Rental Date`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE r.RentDate < '2020-01-01'
  AND r.PickedUpAt IS NOT NULL
  AND r.Paid = 0
ORDER BY r.CustomerID ASC, r.RentDate ASC;

-- Query Q1f | Student Name: Ziqian Zhao | MMU ID: 21909483 | Section 1 | S6
-- Maintenance history of boat ID 1
SELECT m.RefNo AS `Ref No`,
       m.JobType AS `Job Type`,
       m.FaultDetails,
       m.FaultDate AS `Fault Date`,
       m.UnavailableFrom,
       m.ActionTaken,
       m.ActionDate,
       m.Priority
FROM Maintenance m
WHERE m.BoatNumber = 1
ORDER BY COALESCE(m.ActionDate, m.FaultDate, m.UnavailableFrom) DESC, m.RefNo DESC;

-- Query Q2a | Student Name: Shaocheng Xin | MMU ID: 21909407 | Section 2 | S1
-- Normal services in 2020
SELECT CONCAT('B', m.BoatNumber, '-R', m.RefNo, ' ', m.ActionTaken) AS `Maintenance ID and Action`,
       m.ActionDate AS `Maintenance Date`
FROM Maintenance m
WHERE m.JobType = 'Service'
  AND YEAR(m.ActionDate) = 2020
ORDER BY m.ActionDate ASC, m.BoatNumber ASC;

-- Query Q2b | Student Name: Cheng Wei | MMU ID: 21909421 | Section 2 | S2
-- Boats with Blaster or Turbo in the model
SELECT CONCAT(b.BoatNumber, ' ', b.Model) AS `Boat ID and Model`,
       b.PurchasePrice AS `Boat Price`
FROM Boat b
WHERE LOWER(b.Model) LIKE '%blaster%' OR LOWER(b.Model) LIKE '%turbo%'
ORDER BY b.BoatNumber ASC;

-- Query Q2c | Student Name: Yitong Tang | MMU ID: 21909459 | Section 2 | S3
-- Sailboat reservations in October 2020
SELECT CONCAT(r.RentNumber, ' ', pr.BoatClass, ' ', pr.BoatSize) AS `Reservation ID and Class/Size`,
       r.RentDate AS `Rental Date`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE pr.BoatClass = 'Sailboat'
  AND r.RentDate BETWEEN '2020-10-01' AND '2020-10-31'
ORDER BY r.RentDate ASC, r.RentNumber ASC;

-- Query Q2d | Student Name: Yufei Hu | MMU ID: 21909436 | Section 2 | S4
-- Propeller-related maintenance, Jan–Mar 2015
SELECT m.BoatNumber AS `Boat ID`,
       CONCAT('B', m.BoatNumber, '-R', m.RefNo, ' ', m.ActionTaken) AS `Maintenance ID and Action`,
       m.ActionDate AS `Maintenance Date`
FROM Maintenance m
WHERE m.FaultDate BETWEEN '2015-01-01' AND '2015-03-31'
  AND LOWER(CONCAT(COALESCE(m.FaultDetails,''), ' ', COALESCE(m.ActionTaken,''))) LIKE '%propeller%'
ORDER BY m.BoatNumber ASC, m.RefNo ASC;

-- Query Q2e | Student Name: Ziheng Dai | MMU ID: 21909417 | Section 2 | S5
-- Customers whose last name starts with T or A
SELECT c.CustomerID AS `Customer ID`,
       CONCAT(c.FirstName, ' ', c.LastName) AS `Name`
FROM Customer c
WHERE c.LastName LIKE 'T%' OR c.LastName LIKE 'A%'
ORDER BY c.CustomerID ASC;

-- Query Q2f | Student Name: Ziqian Zhao | MMU ID: 21909483 | Section 2 | S6
-- Boats being fixed on 8 July 2019
SELECT COUNT(DISTINCT m.BoatNumber) AS `Boats being fixed on 08/07/2019`
FROM Maintenance m
WHERE m.JobType <> 'Service'
  AND m.UnavailableFrom <= '2019-07-08'
  AND (m.ActionDate IS NULL OR m.ActionDate >= '2019-07-08');

-- Query Q3a | Student Name: Shaocheng Xin | MMU ID: 21909407 | Section 3 | S1
-- Unpaid rentals before 22 October 2020
SELECT COUNT(*) AS `Unpaid rentals before 22/10/2020`
FROM Rent r
WHERE r.PickedUpAt IS NOT NULL
  AND r.Paid = 0
  AND r.RentDate < '2020-10-22';

-- Query Q3b | Student Name: Cheng Wei | MMU ID: 21909421 | Section 3 | S2
-- Average price paid for a rental in 2020
SELECT ROUND(AVG(r.HirePrice), 2) AS `Average Rental Price 2020`
FROM Rent r
WHERE YEAR(r.RentDate) = 2020
  AND r.PickedUpAt IS NOT NULL;

-- Query Q3c | Student Name: Yitong Tang | MMU ID: 21909459 | Section 3 | S3
-- Reservations per week in October 2020
SELECT COUNT(*) AS `Reservations in October 2020`,
       ROUND(COUNT(*) / 4.0, 2) AS `Reservations per Week`
FROM Rent r
WHERE r.RentDate BETWEEN '2020-10-01' AND '2020-10-31';

-- Query Q3d | Student Name: Yufei Hu | MMU ID: 21909436 | Section 3 | S4
-- Motorboat reservations in 2019
SELECT COUNT(*) AS `Motorboat Reservations in 2019`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE pr.BoatClass = 'Motorboat'
  AND YEAR(r.RentDate) = 2019;

-- Query Q3e | Student Name: Ziheng Dai | MMU ID: 21909417 | Section 3 | S5
-- Pump maintenance actions in 2015 up to October
SELECT COUNT(*) AS `Pump maintenance actions completed by end October 2015`
FROM Maintenance m
WHERE m.ActionDate BETWEEN '2015-01-01' AND '2015-10-31'
  AND LOWER(CONCAT(COALESCE(m.FaultDetails,''), ' ', COALESCE(m.ActionTaken,''))) LIKE '%pump%';

-- Query Q3e | Student Name: Ziqian Zhao | MMU ID: 21909483 | Section 3 | S6 | independent variant
-- Pump maintenance actions in 2015 up to October
SELECT COUNT(*) AS `Pump maintenance actions completed by end October 2015`
FROM (
  SELECT m.BoatNumber, m.RefNo
  FROM Maintenance m
  WHERE m.ActionDate >= '2015-01-01' AND m.ActionDate < '2015-11-01'
    AND (LOWER(COALESCE(m.FaultDetails,'')) LIKE '%pump%'
         OR LOWER(COALESCE(m.ActionTaken,'')) LIKE '%pump%')
) AS pump_jobs;

-- Query Q4a | Student Name: Shaocheng Xin | MMU ID: 21909407 | Section 4 | S1
-- Completed boat hires in October 2020 by class and size
SELECT pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       COUNT(*) AS `Number of completed Boat Hires`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE r.ActualDate BETWEEN '2020-10-01' AND '2020-10-31'
  AND r.PickedUpAt IS NOT NULL
GROUP BY pr.BoatClass, pr.BoatSize
ORDER BY COUNT(*) DESC, pr.BoatClass ASC, pr.BoatSize ASC;

-- Query Q4b | Student Name: Cheng Wei | MMU ID: 21909421 | Section 4 | S2
-- Most and least popular reservation classes in 2020
SELECT pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       COUNT(*) AS `Number of Reservations`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE YEAR(r.RentDate) = 2020
GROUP BY pr.BoatClass, pr.BoatSize
ORDER BY COUNT(*) DESC, pr.BoatClass ASC, pr.BoatSize ASC;

-- Query Q4c | Student Name: Yitong Tang | MMU ID: 21909459 | Section 4 | S3
-- Most and least common hire periods since 2018
SELECT r.RentPeriod AS `Hire Period Length`,
       COUNT(*) AS `Number of Reservations`
FROM Rent r
WHERE r.RentDate >= '2018-01-01'
GROUP BY r.RentPeriod
ORDER BY COUNT(*) DESC;

-- Query Q4d | Student Name: Yufei Hu | MMU ID: 21909436 | Section 4 | S4
-- Most popular prices for completed rentals
SELECT r.HirePrice AS `Rental Price`,
       COUNT(*) AS `Number of Completed Rentals`
FROM Rent r
WHERE r.ActualDate IS NOT NULL
GROUP BY r.HirePrice
ORDER BY COUNT(*) DESC, r.HirePrice ASC;

-- Query Q4e | Student Name: Ziheng Dai | MMU ID: 21909417 | Section 4 | S5
-- Class and size with the most stock
SELECT pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       COUNT(*) AS `Stock`
FROM Boat b
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
WHERE NOT EXISTS (SELECT 1 FROM BoatSale s WHERE s.BoatNumber = b.BoatNumber)
GROUP BY pr.BoatClass, pr.BoatSize
ORDER BY COUNT(*) DESC, pr.BoatClass ASC, pr.BoatSize ASC;

-- Query Q4e | Student Name: Ziqian Zhao | MMU ID: 21909483 | Section 4 | S6 | independent variant
-- Class and size with the most stock
SELECT pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       COUNT(*) AS `Stock`
FROM Boat b
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
LEFT JOIN BoatSale s ON s.BoatNumber = b.BoatNumber
WHERE s.BoatNumber IS NULL
GROUP BY pr.BoatClass, pr.BoatSize
ORDER BY COUNT(*) DESC, pr.BoatClass ASC, pr.BoatSize ASC;

-- Query Q5a | Student Name: Shaocheng Xin | MMU ID: 21909407 | Section 5 | S1
-- Unpaid rentals
SELECT r.RentNumber AS `Reservation ID`,
       r.RentDate AS `Rental Date`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       r.HirePrice AS `Rental Price`,
       r.CustomerID AS `Customer ID`,
       c.FirstName AS `First Name`,
       c.LastName AS `Last Name`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
JOIN Customer c ON c.CustomerID = r.CustomerID
WHERE r.PickedUpAt IS NOT NULL
  AND r.Paid = 0
ORDER BY r.RentNumber ASC;

-- Query Q5b | Student Name: Cheng Wei | MMU ID: 21909421 | Section 5 | S2
-- Boats that have never been rented out
SELECT b.BoatNumber AS `Boat ID`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       b.Model
FROM Boat b
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
WHERE NOT EXISTS (SELECT 1 FROM Rent r WHERE r.BoatNumber = b.BoatNumber)
ORDER BY b.BoatNumber ASC;

-- Query Q5c | Student Name: Yitong Tang | MMU ID: 21909459 | Section 5 | S3
-- All boats with manufacturer name
SELECT b.BoatNumber AS `Boat ID`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       b.Model,
       s.SupplierName AS `Manufacturer Name`
FROM Boat b
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
JOIN Manufacturer m ON m.ManufacturerID = b.ManufacturerID
JOIN Supplier s ON s.SupplierID = m.SupplierID
ORDER BY b.BoatNumber ASC;

-- Query Q5d | Student Name: Yufei Hu | MMU ID: 21909436 | Section 5 | S4
-- Boats that have never been maintained
SELECT b.BoatNumber AS `Boat ID`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       b.Model
FROM Boat b
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
WHERE NOT EXISTS (SELECT 1 FROM Maintenance m WHERE m.BoatNumber = b.BoatNumber)
ORDER BY b.BoatNumber ASC;

-- Query Q5e | Student Name: Ziheng Dai | MMU ID: 21909417 | Section 5 | S5
-- Reservations for 20 October 2020
SELECT pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       r.RentPeriod AS `Reservation Period`,
       r.CustomerID AS `Customer ID`,
       CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`
FROM Rent r
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
JOIN Customer c ON c.CustomerID = r.CustomerID
WHERE r.RentDate = '2020-10-20'
ORDER BY pr.BoatClass ASC, pr.BoatSize ASC, r.RentPeriod ASC, r.CustomerID ASC;

-- Query Q5f | Student Name: Ziqian Zhao | MMU ID: 21909483 | Section 5 | S6
-- Boats that were never returned (with email)
SELECT r.BoatNumber AS `Boat ID`,
       r.CustomerID AS `Customer ID`,
       CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`,
       co.Email AS `Customer Email`,
       r.RentDate AS `Rental Date`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`
FROM Rent r
JOIN Customer c ON c.CustomerID = r.CustomerID
JOIN Contact co ON co.ContactID = c.ContactID
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE r.PickedUpAt IS NOT NULL
  AND r.ActualDate IS NULL
ORDER BY r.BoatNumber ASC;

-- Query Q6a | Student Name: Shaocheng Xin | MMU ID: 21909407 | Section 6 | S1
-- Boats that were never returned (with model)
SELECT r.BoatNumber AS `Boat ID`,
       r.CustomerID AS `Customer ID`,
       CONCAT(c.FirstName, ' ', c.LastName) AS `Customer Name`,
       co.Email AS `Customer Email`,
       r.RentDate AS `Rental Date`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       b.Model
FROM Rent r
JOIN Customer c ON c.CustomerID = r.CustomerID
JOIN Contact co ON co.ContactID = c.ContactID
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
JOIN Boat b ON b.BoatNumber = r.BoatNumber
WHERE r.PickedUpAt IS NOT NULL
  AND r.ActualDate IS NULL
ORDER BY r.BoatNumber ASC;

-- Query Q6b | Student Name: Cheng Wei | MMU ID: 21909421 | Section 6 | S2
-- Customers who have rented for more than one day
SELECT r.RentNumber AS `Reservation ID`,
       c.FirstName AS `First Name`,
       c.LastName AS `Last Name`,
       co.Email AS `Email`,
       r.RentDate AS `Rental Date`,
       b.Model,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       r.RentPeriod AS `Rental Period`
FROM Rent r
JOIN Customer c ON c.CustomerID = r.CustomerID
JOIN Contact co ON co.ContactID = c.ContactID
JOIN Boat b ON b.BoatNumber = r.BoatNumber
JOIN PriceRule pr ON pr.ClassAndSize = r.ClassAndSize
WHERE r.PickedUpAt IS NOT NULL
  AND r.Days > 1
ORDER BY r.RentNumber ASC;

-- Query Q6c | Student Name: Yitong Tang | MMU ID: 21909459 | Section 6 | S3
-- Maintenance by class and size, 2015–2020 (excluding services)
SELECT pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       COUNT(*) AS `Maintenance Count`
FROM Maintenance m
JOIN Boat b ON b.BoatNumber = m.BoatNumber
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
WHERE m.JobType <> 'Service'
  AND COALESCE(m.ActionDate, m.FaultDate, m.UnavailableFrom) BETWEEN '2015-01-01' AND '2020-12-31'
GROUP BY pr.BoatClass, pr.BoatSize
ORDER BY COUNT(*) DESC, pr.BoatClass ASC, pr.BoatSize ASC;

-- Query Q6d | Student Name: Yufei Hu | MMU ID: 21909436 | Section 6 | S4
-- Sailing-boat maintenance since 2015 by size
SELECT pr.BoatSize AS `Sailboat Size`,
       COUNT(*) AS `Maintenance Jobs`
FROM Maintenance m
JOIN Boat b ON b.BoatNumber = m.BoatNumber
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
WHERE pr.BoatClass = 'Sailboat'
  AND COALESCE(m.ActionDate, m.FaultDate, m.UnavailableFrom) >= '2015-01-01'
GROUP BY pr.BoatSize
ORDER BY COUNT(*) DESC;

-- Query Q6e | Student Name: Ziheng Dai | MMU ID: 21909417 | Section 6 | S5
-- Blaster model reserved by a customer whose first name starts with T
SELECT r.RentNumber AS `Reservation ID`,
       c.FirstName AS `First Name`,
       c.LastName AS `Last Name`,
       co.Telephone AS `Telephone`,
       b.Model
FROM Rent r
JOIN Customer c ON c.CustomerID = r.CustomerID
JOIN Contact co ON co.ContactID = c.ContactID
JOIN Boat b ON b.BoatNumber = r.BoatNumber
WHERE LOWER(b.Model) LIKE '%blaster%'
  AND c.FirstName LIKE 'T%'
  AND r.RentDate BETWEEN '2020-10-19' AND '2020-10-25'
ORDER BY r.RentDate ASC, r.RentNumber ASC;

-- Query Q6e | Student Name: Ziqian Zhao | MMU ID: 21909483 | Section 6 | S6 | independent variant
-- Blaster model reserved by a customer whose first name starts with T
SELECT r.RentNumber AS `Reservation ID`,
       c.FirstName AS `First Name`,
       c.LastName AS `Last Name`,
       co.Telephone AS `Telephone`,
       b.Model
FROM Rent r
JOIN Customer c ON c.CustomerID = r.CustomerID
JOIN Contact co ON co.ContactID = c.ContactID
JOIN Boat b ON b.BoatNumber = r.BoatNumber
WHERE EXISTS (
        SELECT 1
        FROM Boat b2
        WHERE b2.BoatNumber = r.BoatNumber
          AND LOWER(b2.Model) LIKE '%blaster%'
      )
  AND UPPER(LEFT(c.FirstName, 1)) = 'T'
  AND r.RentDate >= '2020-10-19'
  AND r.RentDate < '2020-10-26'
ORDER BY r.RentDate ASC, r.RentNumber ASC;

-- Query Q7a | Student Name: Shaocheng Xin | MMU ID: 21909407 | Section 7 | S1
-- Percentage of picked-up reservations that were not paid for
SELECT ROUND(100.0 * SUM(CASE WHEN r.Paid = 0 THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 2) AS `Unpaid Percentage`
FROM Rent r
WHERE r.PickedUpAt IS NOT NULL;

-- Query Q7b | Student Name: Cheng Wei | MMU ID: 21909421 | Section 7 | S2
-- Percentage of reservations never picked up
SELECT ROUND(100.0 * SUM(CASE WHEN r.PickedUpAt IS NULL THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0), 2) AS `Never Picked Up Percentage`
FROM Rent r;

-- Query Q7c | Student Name: Yitong Tang | MMU ID: 21909459 | Section 7 | S3
-- Customers with October 2020 rentals and unpaid rentals before 2020
SELECT r.RentNumber AS `Reservation ID`,
       r.CustomerID AS `Customer ID`,
       r.RentDate AS `Rental Date`
FROM Rent r
WHERE r.RentDate BETWEEN '2020-10-20' AND '2020-10-25'
  AND r.PickedUpAt IS NOT NULL
  AND EXISTS (
      SELECT 1
      FROM Rent old
      WHERE old.CustomerID = r.CustomerID
        AND old.RentDate < '2020-01-01'
        AND old.PickedUpAt IS NOT NULL
        AND old.Paid = 0
  )
ORDER BY r.CustomerID ASC, r.RentDate ASC, r.RentNumber ASC;

-- Query Q7d | Student Name: Yufei Hu | MMU ID: 21909436 | Section 7 | S4
-- Boats not serviced since 2018 (from maintenance records)
SELECT b.BoatNumber AS `Boat ID`,
       pr.BoatClass AS `Class`,
       pr.BoatSize AS `Size`,
       b.Model
FROM Boat b
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
WHERE NOT EXISTS (
    SELECT 1
    FROM Maintenance m
    WHERE m.BoatNumber = b.BoatNumber
      AND LOWER(m.JobType) = 'service'
      AND COALESCE(m.ActionDate, m.FaultDate, m.UnavailableFrom) >= '2018-01-01'
)
ORDER BY b.BoatNumber ASC;

-- Query Q7e | Student Name: Ziheng Dai | MMU ID: 21909417 | Section 7 | S5
-- Customers with October 2020 rentals who previously failed to return a boat
SELECT r.RentNumber AS `Reservation ID`,
       r.CustomerID AS `Customer ID`,
       c.FirstName AS `First Name`,
       c.LastName AS `Last Name`,
       co.Telephone AS `Telephone`,
       r.RentDate AS `Rental Date`
FROM Rent r
JOIN Customer c ON c.CustomerID = r.CustomerID
JOIN Contact co ON co.ContactID = c.ContactID
WHERE r.RentDate BETWEEN '2020-10-20' AND '2020-10-25'
  AND r.PickedUpAt IS NOT NULL
  AND EXISTS (
      SELECT 1
      FROM Rent old
      WHERE old.CustomerID = r.CustomerID
        AND old.RentDate < '2020-10-20'
        AND old.PickedUpAt IS NOT NULL
        AND old.ActualDate IS NULL
  )
ORDER BY r.CustomerID ASC, r.RentDate ASC, r.RentNumber ASC;

-- Query Q7f | Student Name: Ziqian Zhao | MMU ID: 21909483 | Section 7 | S6
-- Standard motorboats: stock, booked and under maintenance on 20 October 2020
SELECT
  SUM(CASE WHEN NOT EXISTS (
        SELECT 1 FROM Rent r
        WHERE r.BoatNumber = b.BoatNumber AND r.RentDate = '2020-10-20')
      AND NOT EXISTS (
        SELECT 1 FROM Maintenance m
        WHERE m.BoatNumber = b.BoatNumber
          AND m.UnavailableFrom <= '2020-10-20'
          AND (m.ActionDate IS NULL OR m.ActionDate >= '2020-10-20'))
      THEN 1 ELSE 0 END) AS `Stock`,
  SUM(CASE WHEN EXISTS (
        SELECT 1 FROM Rent r
        WHERE r.BoatNumber = b.BoatNumber AND r.RentDate = '2020-10-20')
      THEN 1 ELSE 0 END) AS `Booked`,
  SUM(CASE WHEN EXISTS (
        SELECT 1 FROM Maintenance m
        WHERE m.BoatNumber = b.BoatNumber
          AND m.UnavailableFrom <= '2020-10-20'
          AND (m.ActionDate IS NULL OR m.ActionDate >= '2020-10-20'))
      THEN 1 ELSE 0 END) AS `Under Maintenance`
FROM Boat b
JOIN PriceRule pr ON pr.ClassAndSize = b.ClassAndSize
WHERE pr.BoatClass = 'Motorboat'
  AND pr.BoatSize = 'Standard'
  AND NOT EXISTS (SELECT 1 FROM BoatSale s WHERE s.BoatNumber = b.BoatNumber);
