CREATE DATABASE AirlineReservationSystem;
USE AirlineReservationSystem;


-- 2. Create Tables with Constraints and Datatypes

CREATE TABLE Userr(
    Username VARCHAR(50) PRIMARY KEY,
    DOB DATE NOT NULL,
    Age INT CHECK (Age >= 0),
    Mobile_no VARCHAR(15) UNIQUE NOT NULL,
    Name VARCHAR(100),
    L_Name VARCHAR(100),
    F_Name VARCHAR(100),
    Gender CHAR(1),
    Address VARCHAR(255),
    City VARCHAR(100) DEFAULT 'Unknown',
    State VARCHAR(100),
    Pincode VARCHAR(10)
);

CREATE TABLE Airline (
    Airline_Name VARCHAR(100) PRIMARY KEY,
    Contact_No VARCHAR(15) UNIQUE NOT NULL
);
alter table Airline
add Total_staff INT,
    Total_Flights INT,
    CEO_Name varchar(23),
    Email VARCHAR(23),
    Airport_hub VARCHAR(23);


CREATE TABLE Flight (
    Flight_no VARCHAR(20) PRIMARY KEY,
    Flight_name VARCHAR(100),
    Source VARCHAR(100) NOT NULL,
    Destination VARCHAR(100) NOT NULL,
    Dep_time TIME,
    Arr_time TIME,
    Distance INT CHECK (Distance > 0),
    Seat_available INT CHECK (Seat_available >= 0),
    Pincode VARCHAR(10),
    Airline_Name VARCHAR(100),
    FOREIGN KEY (Airline_Name) REFERENCES Airline(Airline_Name)
);

CREATE TABLE Class (
    Class_type VARCHAR(50) PRIMARY KEY,  -- Unique class per flight eg. Business_F1001
    Fare DECIMAL(10,2) CHECK (Fare > 0),
    Flight_no VARCHAR(20),
    FOREIGN KEY (Flight_no) REFERENCES Flight(Flight_no)
);

CREATE TABLE Ticket (
    PNR_No VARCHAR(20) PRIMARY KEY,
    Flight_no VARCHAR(20),
    Date_travel DATE NOT NULL,
    Passenger_name VARCHAR(100),
    Class VARCHAR(50),
    Username VARCHAR(50),
    FOREIGN KEY (Flight_no) REFERENCES Flight(Flight_no),
    FOREIGN KEY (Class) REFERENCES Class(Class_type),
    FOREIGN KEY (Username) REFERENCES Userr(Username)
);

CREATE TABLE Payment (
    Transaction_ID VARCHAR(30) PRIMARY KEY,
    PNR_No VARCHAR(20),
    Payment_mode VARCHAR(50),
    Amount DECIMAL(10,2) CHECK (Amount >= 0),
    FOREIGN KEY (PNR_No) REFERENCES Ticket(PNR_No)
);


-- 3. Views
go
CREATE VIEW FlightDetails AS
SELECT 
    f.Flight_no,
    f.Flight_name,
    f.Source,
    f.Destination,
    f.Dep_time,
    f.Arr_time,
    f.Seat_available,
    a.Airline_Name,
    a.Contact_No
FROM Flight f
JOIN Airline a ON f.Airline_Name = a.Airline_Name;

go
CREATE VIEW TicketInfo AS
SELECT 
    t.PNR_No,
    t.Passenger_name,
    t.Date_travel,
    t.Class,
    u.Username,
    u.Name,
    p.Transaction_ID,
    p.Payment_mode,
    p.Amount
FROM Ticket t
JOIN Userr u ON t.Username = u.Username
LEFT JOIN Payment p ON t.PNR_No = p.PNR_No;


-- 4. Triggers

go

CREATE TRIGGER SeatDecreaseAfterBooking
ON Ticket
AFTER INSERT
AS
BEGIN

    UPDATE Flight
    SET Seat_available = Seat_available - 1
    WHERE Flight_no IN (
        SELECT Flight_no
        FROM inserted
    );

END;

go
CREATE TRIGGER SeatIncreaseAfterCancel
ON Ticket
AFTER DELETE
AS
BEGIN

    UPDATE f
    SET Seat_available = Seat_available + 1
    FROM Flight f
    JOIN deleted d
    ON f.Flight_no = d.Flight_no;

END;






go
-- 5. Stored Procedures

CREATE PROCEDURE BookTicket
    @p_PNR_No VARCHAR(20),
    @p_Flight_no VARCHAR(20),
    @p_Date_travel DATE,
    @p_Passenger_name VARCHAR(100),
    @p_Class VARCHAR(50),
    @p_Username VARCHAR(50),
    @p_Transaction_ID VARCHAR(30),
    @p_Payment_mode VARCHAR(50),
    @p_Amount DECIMAL(10,2)
AS
BEGIN
     
    IF NOT EXISTS (
        SELECT 1
        FROM Flight
        WHERE Flight_no = @p_Flight_no
          AND Seat_available > 0
    )
    BEGIN
        PRINT 'No seats available.';
        RETURN;
    END;

    INSERT INTO Ticket
    (PNR_No, Flight_no, Date_travel, Passenger_name, Class, Username)

    VALUES
    (@p_PNR_No, @p_Flight_no, @p_Date_travel,
     @p_Passenger_name, @p_Class, @p_Username);


    INSERT INTO Payment
    (Transaction_ID, PNR_No, Payment_mode, Amount)

    VALUES
    (@p_Transaction_ID, @p_PNR_No,
     @p_Payment_mode, @p_Amount);

END;

go

CREATE PROCEDURE CancelTicket
    @p_PNR_No VARCHAR(20)
AS
BEGIN

    DELETE FROM Payment
    WHERE PNR_No = @p_PNR_No;

    DELETE FROM Ticket
    WHERE PNR_No = @p_PNR_No;

END;









-- User Table
INSERT INTO Userr (Username, DOB, Age, Mobile_no, Name, L_Name, F_Name, Gender, Address, City, State, Pincode) VALUES
('user01', '1990-05-01', 33, '9876543210', 'John', 'Doe', 'John', 'M', '123 Elm St', 'Delhi', 'Delhi', '110001'),
('user02', '1988-08-15', 35, '9876543211', 'Alice', 'Smith', 'Alice', 'F', '456 Oak St', 'Mumbai', 'Maharashtra', '400001'),
('user03', '1995-12-20', 27, '9876543212', 'Bob', 'Johnson', 'Bob', 'M', '789 Pine St', 'Chennai', 'Tamil Nadu', '600001'),
('user04', '1992-07-07', 31, '9876543213', 'Carol', 'Williams', 'Carol', 'F', '321 Maple St', 'Kolkata', 'West Bengal', '700001'),
('user05', '1985-03-25', 38, '9876543214', 'David', 'Brown', 'David', 'M', '654 Birch St', 'Bangalore', 'Karnataka', '560001'),
('user06', '1991-11-30', 31, '9876543215', 'Eve', 'Jones', 'Eve', 'F', '987 Cedar St', 'Hyderabad', 'Telangana', '500001'),
('user07', '1994-09-18', 29, '9876543216', 'Frank', 'Garcia', 'Frank', 'M', '246 Spruce St', 'Ahmedabad', 'Gujarat', '380001'),
('user08', '1987-01-05', 36, '9876543217', 'Grace', 'Martinez', 'Grace', 'F', '135 Willow St', 'Pune', 'Maharashtra', '411001'),
('user09', '1993-06-21', 30, '9876543218', 'Hank', 'Rodriguez', 'Hank', 'M', '864 Chestnut St', 'Jaipur', 'Rajasthan', '302001'),
('user10', '1996-02-12', 28, '9876543219', 'Ivy', 'Lopez', 'Ivy', 'F', '357 Aspen St', 'Lucknow', 'Uttar Pradesh', '226001'),
('user11', '1989-04-03', 34, '9876543220', 'Jack', 'Gonzalez', 'Jack', 'M', '753 Walnut St', 'Kanpur', 'Uttar Pradesh', '208001'),
('user12', '1990-08-29', 33, '9876543221', 'Kathy', 'Wilson', 'Kathy', 'F', '159 Fir St', 'Nagpur', 'Maharashtra', '440001'),
('user13', '1986-10-11', 37, '9876543222', 'Leo', 'Anderson', 'Leo', 'M', '951 Poplar St', 'Indore', 'Madhya Pradesh', '452001'),
('user14', '1991-03-16', 32, '9876543223', 'Mona', 'Thomas', 'Mona', 'F', '753 Cottonwood St', 'Thane', 'Maharashtra', '400601'),
('user15', '1988-07-22', 35, '9876543224', 'Nate', 'Taylor', 'Nate', 'M', '852 Alder St', 'Surat', 'Gujarat', '395001'),
('user16', '1992-09-14', 31, '9876543225', 'Olga', 'Moore', 'Olga', 'F', '654 Redwood St', 'Vadodara', 'Gujarat', '390001'),
('user17', '1993-11-28', 30, '9876543226', 'Paul', 'Jackson', 'Paul', 'M', '123 Sequoia St', 'Nagpur', 'Maharashtra', '440001'),
('user18', '1995-05-09', 28, '9876543227', 'Quinn', 'White', 'Quinn', 'F', '789 Dogwood St', 'Patna', 'Bihar', '800001'),
('user19', '1987-12-31', 36, '9876543228', 'Rita', 'Harris', 'Rita', 'F', '456 Cyprus St', 'Bhopal', 'Madhya Pradesh', '462001'),
('user20', '1990-01-20', 34, '9876543229', 'Sam', 'Martin', 'Sam', 'M', '789 Palm St', 'Coimbatore', 'Tamil Nadu', '641001');

-- Airline Table
INSERT INTO Airline (Airline_Name, Contact_No) VALUES
('Air India', '1111111111'),
('Indigo', '2222222222'),
('SpiceJet', '3333333333'),
('Vistara', '4444444444'),
('GoAir', '5555555555'),
('AirAsia', '6666666666'),
('Jet Airways', '7777777777'),
('TruJet', '8888888888'),
('Alliance Air', '9999999999'),
('Elbee Airlines', '0000000000'),
('Deccan Charters', '1122334455'),
('Blue Dart Aviation', '2233445566'),
('Air Odisha', '3344556677'),
('Star Air', '4455667788'),
('Zoom Air', '5566778899'),
('Air Heritage', '6677889900'),
('Madhya Airlines', '7788990011'),
('Akasa Air', '8899001122'),
('Shivam Air', '9900112233'),
('SIA Airlines', '1010101010');

UPDATE Airline
SET Total_staff = 18000,
    Total_Flights = 120,
    CEO_Name = 'Campbell',
    Email = 'airindia@gmail.com',
    Airport_hub = 'Delhi'
WHERE Airline_Name = 'Air India';

UPDATE Airline
SET Total_staff = 15000,
    Total_Flights = 110,
    CEO_Name = 'Pieter',
    Email = 'indigo@gmail.com',
    Airport_hub = 'Mumbai'
WHERE Airline_Name = 'Indigo';

UPDATE Airline
SET Total_staff = 12000,
    Total_Flights = 95,
    CEO_Name = 'Ajay Singh',
    Email = 'spicejet@gmail.com',
    Airport_hub = 'Delhi'
WHERE Airline_Name = 'SpiceJet';

UPDATE Airline
SET Total_staff = 10000,
    Total_Flights = 80,
    CEO_Name = 'Vinod K',
    Email = 'vistara@gmail.com',
    Airport_hub = 'Delhi'
WHERE Airline_Name = 'Vistara';

UPDATE Airline
SET Total_staff = 8500,
    Total_Flights = 70,
    CEO_Name = 'Kaushik',
    Email = 'goair@gmail.com',
    Airport_hub = 'Mumbai'
WHERE Airline_Name = 'GoAir';

UPDATE Airline
SET Total_staff = 9000,
    Total_Flights = 75,
    CEO_Name = 'Tony',
    Email = 'airasia@gmail.com',
    Airport_hub = 'Bangalore'
WHERE Airline_Name = 'AirAsia';

UPDATE Airline
SET Total_staff = 11000,
    Total_Flights = 85,
    CEO_Name = 'Naresh',
    Email = 'jetairways@gmail.com',
    Airport_hub = 'Mumbai'
WHERE Airline_Name = 'Jet Airways';

UPDATE Airline
SET Total_staff = 4000,
    Total_Flights = 40,
    CEO_Name = 'Rakesh',
    Email = 'trujet@gmail.com',
    Airport_hub = 'Hyderabad'
WHERE Airline_Name = 'TruJet';

UPDATE Airline
SET Total_staff = 5000,
    Total_Flights = 45,
    CEO_Name = 'Sharma',
    Email = 'alliance@gmail.com',
    Airport_hub = 'Delhi'
WHERE Airline_Name = 'Alliance Air';

UPDATE Airline
SET Total_staff = 3500,
    Total_Flights = 30,
    CEO_Name = 'Kumar',
    Email = 'elbee@gmail.com',
    Airport_hub = 'Mumbai'
WHERE Airline_Name = 'Elbee Airlines';

UPDATE Airline
SET Total_staff = 3000,
    Total_Flights = 25,
    CEO_Name = 'Rao',
    Email = 'deccan@gmail.com',
    Airport_hub = 'Hyderabad'
WHERE Airline_Name = 'Deccan Charters';

UPDATE Airline
SET Total_staff = 2800,
    Total_Flights = 22,
    CEO_Name = 'Mahesh',
    Email = 'bluedart@gmail.com',
    Airport_hub = 'Chennai'
WHERE Airline_Name = 'Blue Dart Aviation';

UPDATE Airline
SET Total_staff = 2000,
    Total_Flights = 18,
    CEO_Name = 'Patnaik',
    Email = 'odisha@gmail.com',
    Airport_hub = 'Bhubaneswar'
WHERE Airline_Name = 'Air Odisha';

UPDATE Airline
SET Total_staff = 2500,
    Total_Flights = 20,
    CEO_Name = 'Joshi',
    Email = 'starair@gmail.com',
    Airport_hub = 'Bangalore'
WHERE Airline_Name = 'Star Air';

UPDATE Airline
SET Total_staff = 2200,
    Total_Flights = 19,
    CEO_Name = 'Verma',
    Email = 'zoomair@gmail.com',
    Airport_hub = 'Delhi'
WHERE Airline_Name = 'Zoom Air';

UPDATE Airline
SET Total_staff = 2600,
    Total_Flights = 21,
    CEO_Name = 'Thomas',
    Email = 'heritage@gmail.com',
    Airport_hub = 'Chennai'
WHERE Airline_Name = 'Air Heritage';

UPDATE Airline
SET Total_staff = 2400,
    Total_Flights = 17,
    CEO_Name = 'Singh',
    Email = 'madhya@gmail.com',
    Airport_hub = 'Nagpur'
WHERE Airline_Name = 'Madhya Airlines';

UPDATE Airline
SET Total_staff = 9500,
    Total_Flights = 78,
    CEO_Name = 'Vinay',
    Email = 'akasa@gmail.com',
    Airport_hub = 'Mumbai'
WHERE Airline_Name = 'Akasa Air';

UPDATE Airline
SET Total_staff = 1800,
    Total_Flights = 15,
    CEO_Name = 'Shivam',
    Email = 'shivamair@gmail.com',
    Airport_hub = 'Ahmedabad'
WHERE Airline_Name = 'Shivam Air';

UPDATE Airline
SET Total_staff = 7000,
    Total_Flights = 60,
    CEO_Name = 'Rahul',
    Email = 'sia@gmail.com',
    Airport_hub = 'Pune'
WHERE Airline_Name = 'SIA Airlines';

-- Flight Table
INSERT INTO Flight (Flight_no, Flight_name, Source, Destination, Dep_time, Arr_time, Distance, Seat_available, Pincode, Airline_Name) VALUES
('F1001', 'AirIndiaExpress', 'Delhi', 'Mumbai', '06:00:00', '08:00:00', 800, 100, '110001', 'Air India'),
('F1002', 'IndigoFly', 'Mumbai', 'Chennai', '09:00:00', '11:30:00', 1200, 80, '400001', 'Indigo'),
('F1003', 'SpiceJetRapid', 'Chennai', 'Bangalore', '14:00:00', '15:30:00', 600, 50, '600001', 'SpiceJet'),
('F1004', 'VistaraLux', 'Bangalore', 'Hyderabad', '12:00:00', '13:15:00', 500, 70, '560001', 'Vistara'),
('F1005', 'GoAirComfort', 'Hyderabad', 'Delhi', '16:00:00', '18:30:00', 1400, 60, '500001', 'GoAir'),
('F1006', 'AirAsiaSwift', 'Delhi', 'Chennai', '19:00:00', '21:30:00', 1400, 90, '110001', 'AirAsia'),
('F1007', 'JetAirwaysElite', 'Mumbai', 'Delhi', '07:30:00', '09:30:00', 800, 75, '400001', 'Jet Airways'),
('F1008', 'TruJetFly', 'Delhi', 'Kolkata', '10:00:00', '12:45:00', 1300, 55, '110001', 'TruJet'),
('F1009', 'AllianceExpress', 'Kolkata', 'Mumbai', '18:00:00', '20:30:00', 1500, 65, '700001', 'Alliance Air'),
('F1010', 'ElbeeSpeed', 'Mumbai', 'Hyderabad', '05:00:00', '06:30:00', 600, 40, '400001', 'Elbee Airlines'),
('F1011', 'DeccanAir', 'Hyderabad', 'Chennai', '08:00:00', '09:30:00', 625, 50, '500001', 'Deccan Charters'),
('F1012', 'BlueDartFly', 'Bangalore', 'Delhi', '13:00:00', '15:30:00', 1400, 80, '560001', 'Blue Dart Aviation'),
('F1013', 'OdishaAir', 'Delhi', 'Bangalore', '17:30:00', '20:00:00', 1400, 75, '110001', 'Air Odisha'),
('F1014', 'StarAirFast', 'Pune', 'Mumbai', '06:45:00', '07:30:00', 150, 60, '411001', 'Star Air'),
('F1015', 'ZoomAirJet', 'Mumbai', 'Pune', '18:45:00', '19:30:00', 150, 45, '400001', 'Zoom Air'),
('F1016', 'HeritageFly', 'Chennai', 'Kolkata', '21:00:00', '23:30:00', 1300, 55, '600001', 'Air Heritage'),
('F1017', 'MadhyaAir', 'Nagpur', 'Delhi', '05:15:00', '07:45:00', 1100, 65, '440001', 'Madhya Airlines'),
('F1018', 'AkasaSwift', 'Delhi', 'Ahmedabad', '13:30:00', '15:30:00', 950, 75, '110001', 'Akasa Air'),
('F1019', 'ShivamFly', 'Ahmedabad', 'Pune', '14:00:00', '16:00:00', 850, 40, '380001', 'Shivam Air'),
('F1020', 'SIAExpress', 'Pune', 'Delhi', '20:15:00', '22:45:00', 1400, 85, '411001', 'SIA Airlines');

-- Class Table
INSERT INTO Class (Class_type, Fare, Flight_no) VALUES
('Business_F1001', 5000, 'F1001'),
('Economy_F1001', 2000, 'F1001'),
('Business_F1002', 5200, 'F1002'),
('Economy_F1002', 2100, 'F1002'),
('Business_F1003', 4800, 'F1003'),
('Economy_F1003', 1900, 'F1003'),
('Business_F1004', 5300, 'F1004'),
('Economy_F1004', 2200, 'F1004'),
('Business_F1005', 5100, 'F1005'),
('Economy_F1005', 2000, 'F1005'),
('Business_F1006', 5200, 'F1006'),
('Economy_F1006', 2100, 'F1006'),
('Business_F1007', 5300, 'F1007'),
('Economy_F1007', 2200, 'F1007'),
('Business_F1008', 5000, 'F1008'),
('Economy_F1008', 2000, 'F1008'),
('Business_F1009', 5400, 'F1009'),
('Economy_F1009', 2300, 'F1009'),
('Business_F1010', 4900, 'F1010'),
('Economy_F1010', 1800, 'F1010');

-- Ticket Table
INSERT INTO Ticket (PNR_No, Flight_no, Date_travel, Passenger_name, Class, Username) VALUES
('PNR001', 'F1001', '2024-06-01', 'John Doe', 'Economy_F1001', 'user01'),
('PNR002', 'F1002', '2024-06-05', 'Alice Smith', 'Business_F1002', 'user02'),
('PNR003', 'F1003', '2024-06-10', 'Bob Johnson', 'Economy_F1003', 'user03'),
('PNR004', 'F1004', '2024-06-15', 'Carol Williams', 'Economy_F1004', 'user04'),
('PNR005', 'F1005', '2024-06-20', 'David Brown', 'Business_F1005', 'user05'),
('PNR006', 'F1006', '2024-06-25', 'Eve Jones', 'Business_F1006', 'user06'),
('PNR007', 'F1007', '2024-06-30', 'Frank Garcia', 'Economy_F1007', 'user07'),
('PNR008', 'F1008', '2024-07-05', 'Grace Martinez', 'Economy_F1008', 'user08'),
('PNR009', 'F1009', '2024-07-10', 'Hank Rodriguez', 'Business_F1009', 'user09'),
('PNR010', 'F1010', '2024-07-15', 'Ivy Lopez', 'Economy_F1010', 'user10'),
('PNR011', 'F1001', '2024-07-20', 'Jack Gonzalez', 'Business_F1001', 'user11'),
('PNR012', 'F1002', '2024-07-25', 'Kathy Wilson', 'Economy_F1002', 'user12'),
('PNR013', 'F1003', '2024-07-30', 'Leo Anderson', 'Business_F1003', 'user13'),
('PNR014', 'F1004', '2024-08-04', 'Mona Thomas', 'Business_F1004', 'user14'),
('PNR015', 'F1005', '2024-08-09', 'Nate Taylor', 'Economy_F1005', 'user15'),
('PNR016', 'F1006', '2024-08-14', 'Olga Moore', 'Economy_F1006', 'user16'),
('PNR017', 'F1007', '2024-08-19', 'Paul Jackson', 'Business_F1007', 'user17'),
('PNR018', 'F1008', '2024-08-24', 'Quinn White', 'Business_F1008', 'user18'),
('PNR019', 'F1009', '2024-08-29', 'Rita Harris', 'Economy_F1009', 'user19'),
('PNR020', 'F1010', '2024-09-03', 'Sam Martin', 'Business_F1010', 'user20');

-- Payment Table
INSERT INTO Payment (Transaction_ID, PNR_No, Payment_mode, Amount) VALUES
('TXN001', 'PNR001', 'Credit Card', 2000),
('TXN002', 'PNR002', 'Debit Card', 5200),
('TXN003', 'PNR003', 'UPI', 1900),
('TXN004', 'PNR004', 'Credit Card', 2200),
('TXN005', 'PNR005', 'Net Banking', 5100),
('TXN006', 'PNR006', 'UPI', 5200),
('TXN007', 'PNR007', 'Credit Card', 2200),
('TXN008', 'PNR008', 'Debit Card', 2000),
('TXN009', 'PNR009', 'Net Banking', 5400),
('TXN010', 'PNR010', 'UPI', 1800),
('TXN011', 'PNR011', 'Credit Card', 5000),
('TXN012', 'PNR012', 'Debit Card', 2100),
('TXN013', 'PNR013', 'Net Banking', 4800),
('TXN014', 'PNR014', 'UPI', 5300),
('TXN015', 'PNR015', 'Credit Card', 2000),
('TXN016', 'PNR016', 'Debit Card', 2100),
('TXN017', 'PNR017', 'Net Banking', 5300),
('TXN018', 'PNR018', 'UPI', 5000),
('TXN019', 'PNR019', 'Credit Card', 2300),
('TXN020', 'PNR020', 'Debit Card', 4900);

select*from Userr;
select * from Airline;
select* from Flight;
select* from Class;
select* from Ticket;
select* from Payment;
 
 go
 --exec sp_help Userr;
 create procedure AllOPerations AS begin
 --user registration
INSERT INTO Userr
(Username, DOB, Age, Mobile_no, Name, L_Name, F_Name, Gender, Address, City, State, Pincode)
VALUES
('user21','1991-11-30',34,'5673489230','Khan','Aisha','Khan','F',
'Street 26','Meerut','UP','250001');

--user login
SELECT* FROM Userr where username='user20' AND Mobile_no='9876543229';

--search flights
SELECT f.Flight_no, f.Flight_name, f.Dep_time, f.Arr_time, f.Seat_available, a.Airline_Name
FROM Flight f
JOIN Airline a ON f.Airline_Name = a.Airline_Name
WHERE f.Source = 'Delhi' AND f.Destination = 'Mumbai'
ORDER BY f.Dep_time ASC;

--view availabel seats
SELECT Flight_no, Flight_name, Seat_available
FROM Flight;

--Checking class fares on flight F1001)
SELECT Class_type, Fare 
FROM Class
WHERE Flight_no = 'F1001';


--5. Book a Ticket (Using Stored Procedure)
EXEC BookTicket 
    @p_PNR_No = 'PNR021',
    @p_Flight_no = 'F1001',
    @p_Date_travel = '2024-10-05',
    @p_Passenger_name = 'Sara Khan',
    @p_Class = 'Economy_F1001',
    @p_Username = 'user21',
    @p_Transaction_ID = 'TXN021',
    @p_Payment_mode = 'Credit Card',
    @p_Amount = 2000;

--select* from Userr where Username='user21';
--view ticket details 
SELECT *
FROM Ticket
WHERE Username='user21';

--view payment details 
SELECT *
FROM Payment
WHERE PNR_No='PNR021';

--cancel a ticket
EXEC CancelTicket @p_PNR_No = 'PNR021';

--check updated seats 
SELECT Flight_no, Seat_available
FROM Flight
WHERE Flight_no='F1001';

--total tickets bookes
SELECT COUNT(*) AS Total_Tickets
FROM Ticket;

end;
exec AllOPerations;

sp_helptext Alloperations;




