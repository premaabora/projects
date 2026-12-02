USE [AirlineReservationSystem]
GO
/****** Object:  StoredProcedure [dbo].[BookTicket]    Script Date: 02-12-2026 02:12:32 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [dbo].[BookTicket]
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
   BEGIN TRY 
     BEGIN TRANSACTION;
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

     COMMIT TRANSACTION;
     END TRY
     BEGIN CATCH
         IF @@TRANCOUNT>0
             ROLLBACK TRANSACTION;

         THROW;

     END CATCH
END;

