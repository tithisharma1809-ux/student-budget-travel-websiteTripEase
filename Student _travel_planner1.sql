-- STUDENT & BUDGET MULTI-TRAVEL PLANNER
-- ==========================================
SELECT @@SERVERNAME;

USE master;
GO

-- 1. Create database if it does not exist
IF DB_ID('travel_planner') IS NULL
BEGIN
    CREATE DATABASE travel_planner;
END
GO

USE travel_planner;
GO

-- ==========================================
-- 2. DROP EXISTING TABLES (Safely from Child to Parent)
-- This fixes the "There is already an object named '...' in the database" errors!

DROP TABLE IF EXISTS payment;
DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS cab;
DROP TABLE IF EXISTS trip_search;
DROP TABLE IF EXISTS budget;
DROP TABLE IF EXISTS student;
DROP TABLE IF EXISTS transport;
DROP TABLE IF EXISTS user_login;
GO

-- ==========================================
-- 3. CREATE TABLES

CREATE TABLE user_login (
    login_id INT IDENTITY(1,1) PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(10) DEFAULT 'Student' 
        CHECK (role IN ('Admin','Student')),
    created_at DATETIME DEFAULT GETDATE()
);

CREATE TABLE student (
    student_id INT IDENTITY(1,1) PRIMARY KEY,
    login_id INT UNIQUE NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    FOREIGN KEY (login_id) REFERENCES user_login(login_id)
);

CREATE TABLE budget (
    budget_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT,
    max_budget DECIMAL(10,2) CHECK (max_budget > 0),
    preferred_currency VARCHAR(10) DEFAULT 'INR',
    FOREIGN KEY (student_id) REFERENCES student(student_id)
);

CREATE TABLE trip_search (
    search_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT,
    source VARCHAR(100) NOT NULL,
    destination VARCHAR(100) NOT NULL,
    travelers INT CHECK (travelers >= 1),

    CHECK (LEN(LTRIM(RTRIM(source))) > 0),
    CHECK (LEN(LTRIM(RTRIM(destination))) > 0),
    CHECK (source <> destination),

    FOREIGN KEY (student_id) REFERENCES student(student_id)
);


CREATE TABLE transport (
    transport_id INT IDENTITY(1,1) PRIMARY KEY,
    transport_category VARCHAR(20) CHECK 
    (transport_category IN ('L1_Airlines','L2_Train','L3_Bus','L4_Cab')),
    transport_name VARCHAR(100),
    source VARCHAR(100),
    destination VARCHAR(100),
    price_per_person DECIMAL(10,2) CHECK (price_per_person >= 0),
    departure_time DATETIME
);

CREATE TABLE cab (
    cab_id INT IDENTITY(1,1) PRIMARY KEY,
    transport_id INT UNIQUE,
    cab_type VARCHAR(20) CHECK (cab_type IN ('Private','Sharing')),
    driver_name VARCHAR(100),
    vehicle_number VARCHAR(20),
    FOREIGN KEY (transport_id) REFERENCES transport(transport_id)
);

CREATE TABLE booking (
    booking_id INT IDENTITY(1,1) PRIMARY KEY,
    student_id INT,
    transport_id INT,
    travelers INT,
    total_cost DECIMAL(10,2),
    booking_status VARCHAR(20) DEFAULT 'Pending',
    CHECK (booking_status IN ('Pending','Confirmed','Cancelled')),
    FOREIGN KEY (student_id) REFERENCES student(student_id),
    FOREIGN KEY (transport_id) REFERENCES transport(transport_id)
);

CREATE TABLE payment (
    payment_id INT IDENTITY(1,1) PRIMARY KEY,
    booking_id INT UNIQUE,
    payment_mode VARCHAR(50),
    payment_status VARCHAR(20) DEFAULT 'Success',
    amount_paid DECIMAL(10,2),

    CHECK (payment_mode IN 
    ('UPI - PhonePe','UPI - Paytm','UPI - GPay','Credit Card','Cash')),
    CHECK (payment_status IN ('Success','Failed','Pending')),

    FOREIGN KEY (booking_id) REFERENCES booking(booking_id)
);

-- ==========================================
-- 4. INSERT DATA (DML)

-- USERS
INSERT INTO user_login (username, password_hash) VALUES
('aarav.sharma','pass123'), ('vivaan.patel','pass123'), ('aditya.verma','pass123'),
('vihaan.reddy','pass123'), ('arjun.mehta','pass123'), ('sai.kumar','pass123'),
('krishna.nair','pass123'), ('rohan.das','pass123'), ('rahul.mishra','pass123'),
('anish.kapoor','pass123'), ('priya.sharma','pass123'), ('ananya.iyer','pass123'),
('isha.gupta','pass123'), ('kavya.nair','pass123'), ('neha.patel','pass123'),
('pooja.singh','pass123'), ('rhea.jain','pass123'), ('tanvi.verma','pass123'),
('megha.reddy','pass123'), ('sneha.kulkarni','pass123'),
('karan.malhotra','pass123'), ('deepak.yadav','pass123'), ('harsh.agrawal','pass123'),
('aman.singh','pass123'), ('nikhil.joshi','pass123'),
('simran.kaur','pass123'), ('aisha.khan','pass123'), ('fatima.shaikh','pass123'),
('zoya.ansari','pass123'), ('hina.khan','pass123'),
('yash.pawar','pass123'), ('omkar.patil','pass123'), ('pratik.shinde','pass123'),
('sachin.tambe','pass123'), ('mayur.deshmukh','pass123'),
('rahul.chavan','pass123'), ('saurabh.more','pass123'), ('tejas.patil','pass123'),
('amit.bhosale','pass123'), ('vinayak.jadhav','pass123'),
('ankita.sharma','pass123'), ('divya.patel','pass123'), ('shruti.joshi','pass123'),
('pallavi.kulkarni','pass123'), ('sonal.shah','pass123'),
('riya.mehta','pass123'), ('komal.agarwal','pass123'), ('payal.verma','pass123'),
('neha.shinde','pass123'), ('tanisha.patel','pass123');

-- STUDENTS
INSERT INTO student (login_id, first_name, last_name, email, phone) VALUES
(1,'Aarav','Sharma','aarav.sharma@gmail.com','9876543201'),
(2,'Vivaan','Patel','vivaan.patel@gmail.com','9876543202'),
(3,'Aditya','Verma','aditya.verma@gmail.com','9876543203'),
(4,'Vihaan','Reddy','vihaan.reddy@gmail.com','9876543204'),
(5,'Arjun','Mehta','arjun.mehta@gmail.com','9876543205'),
(6,'Sai','Kumar','sai.kumar@gmail.com','9876543206'),
(7,'Krishna','Nair','krishna.nair@gmail.com','9876543207'),
(8,'Rohan','Das','rohan.das@gmail.com','9876543208'),
(9,'Rahul','Mishra','rahul.mishra@gmail.com','9876543209'),
(10,'Anish','Kapoor','anish.kapoor@gmail.com','9876543210'),
(11,'Priya','Sharma','priya.sharma@gmail.com','9876543211'),
(12,'Ananya','Iyer','ananya.iyer@gmail.com','9876543212'),
(13,'Isha','Gupta','isha.gupta@gmail.com','9876543213'),
(14,'Kavya','Nair','kavya.nair@gmail.com','9876543214'),
(15,'Neha','Patel','neha.patel@gmail.com','9876543215'),
(16,'Pooja','Singh','pooja.singh@gmail.com','9876543216'),
(17,'Rhea','Jain','rhea.jain@gmail.com','9876543217'),
(18,'Tanvi','Verma','tanvi.verma@gmail.com','9876543218'),
(19,'Megha','Reddy','megha.reddy@gmail.com','9876543219'),
(20,'Sneha','Kulkarni','sneha.kulkarni@gmail.com','9876543220'),
(21,'Karan','Malhotra','karan.malhotra@gmail.com','9876543221'),
(22,'Deepak','Yadav','deepak.yadav@gmail.com','9876543222'),
(23,'Harsh','Agrawal','harsh.agrawal@gmail.com','9876543223'),
(24,'Aman','Singh','aman.singh@gmail.com','9876543224'),
(25,'Nikhil','Joshi','nikhil.joshi@gmail.com','9876543225'),
(26,'Simran','Kaur','simran.kaur@gmail.com','9876543226'),
(27,'Aisha','Khan','aisha.khan@gmail.com','9876543227'),
(28,'Fatima','Shaikh','fatima.shaikh@gmail.com','9876543228'),
(29,'Zoya','Ansari','zoya.ansari@gmail.com','9876543229'),
(30,'Hina','Khan','hina.khan@gmail.com','9876543230'),
(31,'Yash','Pawar','yash.pawar@gmail.com','9876543231'),
(32,'Omkar','Patil','omkar.patil@gmail.com','9876543232'),
(33,'Pratik','Shinde','pratik.shinde@gmail.com','9876543233'),
(34,'Sachin','Tambe','sachin.tambe@gmail.com','9876543234'),
(35,'Mayur','Deshmukh','mayur.deshmukh@gmail.com','9876543235'),
(36,'Rahul','Chavan','rahul.chavan@gmail.com','9876543236'),
(37,'Saurabh','More','saurabh.more@gmail.com','9876543237'),
(38,'Tejas','Patil','tejas.patil@gmail.com','9876543238'),
(39,'Amit','Bhosale','amit.bhosale@gmail.com','9876543239'),
(40,'Vinayak','Jadhav','vinayak.jadhav@gmail.com','9876543240'),
(41,'Ankita','Sharma','ankita.sharma@gmail.com','9876543241'),
(42,'Divya','Patel','divya.patel@gmail.com','9876543242'),
(43,'Shruti','Joshi','shruti.joshi@gmail.com','9876543243'),
(44,'Pallavi','Kulkarni','pallavi.kulkarni@gmail.com','9876543244'),
(45,'Sonal','Shah','sonal.shah@gmail.com','9876543245'),
(46,'Riya','Mehta','riya.mehta@gmail.com','9876543246'),
(47,'Komal','Agarwal','komal.agarwal@gmail.com','9876543247'),
(48,'Payal','Verma','payal.verma@gmail.com','9876543248'),
(49,'Neha','Shinde','neha.shinde@gmail.com','9876543249'),
(50,'Tanisha','Patel','tanisha.patel@gmail.com','9876543250');
select * from student;

-- TRIP SEARCH
INSERT INTO trip_search (student_id, source, destination, travelers) VALUES
(1,'Mumbai','Goa',2),
(2,'Delhi','Mumbai',1),
(3,'Pune','Bangalore',3),
(4,'Hyderabad','Chennai',2),
(5,'Nagpur','Goa',1),
(6,'Mumbai','Delhi',2),
(7,'Chennai','Bangalore',1),
(8,'Pune','Goa',4),
(9,'Delhi','Jaipur',2),
(10,'Bangalore','Hyderabad',1),
(11,'Mumbai','Pune',2),
(12,'Ahmedabad','Mumbai',3),
(13,'Nagpur','Delhi',1),
(14,'Chennai','Hyderabad',2),
(15,'Goa','Mumbai',2),
(16,'Delhi','Goa',1),
(17,'Pune','Mumbai',3),
(18,'Hyderabad','Bangalore',2),
(19,'Jaipur','Delhi',1),
(20,'Mumbai','Ahmedabad',2);

-- BUDGET
INSERT INTO budget (student_id, max_budget, preferred_currency) VALUES
(1,5000,'INR'),(2,7000,'INR'),(3,9000,'INR'),(4,6000,'INR'),(5,4000,'INR'),
(6,10000,'INR'),(7,3500,'INR'),(8,8000,'INR'),(9,7500,'INR'),(10,12000,'INR'),
(11,5500,'INR'),(12,9500,'INR'),(13,3000,'INR'),(14,6500,'INR'),(15,7000,'INR'),
(16,11000,'INR'),(17,8500,'INR'),(18,9000,'INR'),(19,4500,'INR'),(20,6000,'INR'),
(21,10000,'INR'),(22,5000,'INR'),(23,7200,'INR'),(24,6800,'INR'),(25,7500,'INR'),
(26,8200,'INR'),(27,9400,'INR'),(28,5300,'INR'),(29,4800,'INR'),(30,6200,'INR'),
(31,7100,'INR'),(32,8900,'INR'),(33,9200,'INR'),(34,6700,'INR'),(35,7600,'INR'),
(36,8100,'INR'),(37,9700,'INR'),(38,4300,'INR'),(39,5600,'INR'),(40,6900,'INR'),
(41,7200,'INR'),(42,8500,'INR'),(43,9100,'INR'),(44,4800,'INR'),(45,5300,'INR'),
(46,6600,'INR'),(47,7400,'INR'),(48,8800,'INR'),(49,9900,'INR'),(50,10500,'INR');

-- TRANSPORT OPTIONS
INSERT INTO transport (transport_category, transport_name, source, destination, price_per_person, departure_time) VALUES
-- Flights
('L1_Airlines','IndiGo 6E101','Mumbai','Delhi',4500,GETDATE()),
('L1_Airlines','Air India AI202','Delhi','Goa',5500,GETDATE()),
('L1_Airlines','SpiceJet SG303','Pune','Bangalore',4000,GETDATE()),

-- Trains
('L2_Train','Rajdhani Express','Delhi','Mumbai',2500,GETDATE()),
('L2_Train','Duronto Express','Mumbai','Goa',1800,GETDATE()),
('L2_Train','Shatabdi Express','Chennai','Bangalore',1500,GETDATE()),

-- Bus
('L3_Bus','VRL Volvo','Nagpur','Goa',1800,GETDATE()),
('L3_Bus','RedBus Sleeper','Pune','Mumbai',900,GETDATE()),
('L3_Bus','Orange Travels','Hyderabad','Bangalore',1200,GETDATE()),

-- Cab
('L4_Cab','Ola Outstation','Mumbai','Goa',8000,GETDATE()),
('L4_Cab','Uber Intercity','Pune','Mumbai',1500,GETDATE()),
('L4_Cab','Rapido Cab','Bangalore','Hyderabad',2000,GETDATE());

-- CAB DETAILS
INSERT INTO cab (transport_id, cab_type, driver_name, vehicle_number) VALUES
(10,'Private','Ramesh Singh','MH01AB1234'),
(11,'Sharing','Suresh Patel','MH12XY5678'),
(12,'Private','Anil Kumar','KA05MN4321');


-- ==========================================
-- 5. QUERY SET 

-- Quick Select to show tables are populated
SELECT TOP 5 * FROM student;

-- 1. Search transport (Nagpur → Goa)
SELECT * 
FROM transport
WHERE source = 'Nagpur' AND destination = 'Goa';

-- 2. Sort transport by price (low to high)
SELECT * 
FROM transport
ORDER BY price_per_person ASC;

-- 3. Budget-based filtering
SELECT t.*
FROM transport t
JOIN budget b ON b.student_id = 1
WHERE t.price_per_person <= b.max_budget;

-- 4. Show only flights
SELECT * 
FROM transport
WHERE transport_category = 'L1_Airlines';

-- 5. Show all cab details
SELECT t.transport_name, c.cab_type, c.driver_name
FROM transport t
JOIN cab c ON t.transport_id = c.transport_id;

-- 6. Show sharing cabs only
SELECT t.transport_name, c.driver_name
FROM transport t
JOIN cab c ON t.transport_id = c.transport_id
WHERE c.cab_type = 'Sharing';

-- 7. Total cost calculation (for 2 travelers)
SELECT transport_name,
       price_per_person,
       price_per_person * 2 AS total_cost
FROM transport;

-- 8. Show all bookings
SELECT * FROM booking;

-- 9. Booking with student name
SELECT s.first_name, b.booking_id, b.total_cost
FROM booking b
JOIN student s ON b.student_id = s.student_id;

-- 10. Full booking details
SELECT 
    s.first_name,
    t.transport_category,
    t.source,
    t.destination,
    b.travelers,
    b.total_cost
FROM booking b
JOIN student s ON b.student_id = s.student_id
JOIN transport t ON b.transport_id = t.transport_id;

-- 11. Booking + payment details
SELECT 
    s.first_name,
    b.total_cost,
    p.payment_mode,
    p.payment_status
FROM booking b
JOIN student s ON b.student_id = s.student_id
LEFT JOIN payment p ON b.booking_id = p.booking_id;

-- 12. Count total students
SELECT COUNT(*) AS total_users 
FROM student;

-- 13. Average budget
SELECT AVG(max_budget) AS avg_budget 
FROM budget;

-- 14. Highest transport price
SELECT MAX(price_per_person) AS highest_price 
FROM transport;

-- 15. Lowest transport price
SELECT MIN(price_per_person) AS lowest_price 
FROM transport;

-- 16. Booking count per student
SELECT student_id, COUNT(*) AS total_bookings
FROM booking
GROUP BY student_id;

-- 17. Total revenue
SELECT SUM(total_cost) AS total_revenue
FROM booking;

-- 18. Students with booking > 5000
SELECT s.first_name, b.total_cost
FROM booking b
JOIN student s ON b.student_id = s.student_id
WHERE b.total_cost > 5000;

-- 19. Transport within student budget
SELECT s.first_name, t.transport_name, t.price_per_person
FROM student s
JOIN budget b ON s.student_id = b.student_id
JOIN transport t ON t.price_per_person <= b.max_budget;

-- 20. Most expensive booking
SELECT TOP 1 *
FROM booking
ORDER BY total_cost DESC;

-- FINAL JOIN OUTPUT (FOR DASHBOARD)
SELECT 
    s.first_name,
    t.transport_category,
    t.source,
    t.destination,
    b.total_cost,
    p.payment_mode
FROM booking b
JOIN student s ON b.student_id = s.student_id
JOIN transport t ON b.transport_id = t.transport_id
LEFT JOIN payment p ON b.booking_id = p.booking_id;

SELECT  * FROM user_login;
