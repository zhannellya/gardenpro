using System;
using System.Data;
using System.Data.SqlClient;

namespace GardenPro.Helpers
{
    /// <summary>
    /// Электронды кезек нөмірлерін күн сайын әр қызмет үшін 001-ден бастап береді.
    /// </summary>
    public static class QueueHelper
    {
        public const string StatusWaiting = "Күтуде";
        public const string StatusCalled = "Шақырылды";
        public const string StatusServing = "Қызмет көрсетілуде";
        public const string StatusDone = "Аяқталды";
        public const string StatusAbsent = "Келмеді";
        public const string StatusCancelled = "Болдырылмады";

        public static int FindOrCreateCustomer(string fullName, string iin, string phone, string email)
        {
            iin = string.IsNullOrWhiteSpace(iin) ? string.Empty : iin.Trim();
            object existing = Database.Scalar(
                @"SELECT TOP 1 CustomerId FROM Customers
                  WHERE (@IIN <> '' AND IIN = @IIN) OR Email = @Email OR Phone = @Phone",
                Database.Param("@IIN", iin),
                Database.Param("@Email", email),
                Database.Param("@Phone", phone));

            if (existing != null && existing != DBNull.Value)
            {
                int customerId = Convert.ToInt32(existing);
                Database.Execute(
                    @"UPDATE Customers
                      SET FullName = @FullName,
                          Phone = @Phone,
                          Email = @Email,
                          IIN = CASE WHEN @IIN = '' THEN IIN ELSE @IIN END
                      WHERE CustomerId = @CustomerId",
                    Database.Param("@FullName", fullName),
                    Database.Param("@IIN", iin),
                    Database.Param("@Phone", phone),
                    Database.Param("@Email", email),
                    Database.Param("@CustomerId", customerId));
                return customerId;
            }

            object id = Database.Scalar(
                @"INSERT INTO Customers (FullName, IIN, Phone, Email)
                  OUTPUT INSERTED.CustomerId
                  VALUES (@FullName, NULLIF(@IIN, ''), @Phone, @Email)",
                Database.Param("@FullName", fullName),
                Database.Param("@IIN", iin),
                Database.Param("@Phone", phone),
                Database.Param("@Email", email));
            return Convert.ToInt32(id);
        }

        public static string CreateTicket(int customerId, int serviceId, string productInfo, string comment)
        {
            using (SqlConnection connection = Database.Open())
            using (SqlTransaction transaction = connection.BeginTransaction(IsolationLevel.Serializable))
            {
                try
                {
                    string serviceCode;
                    using (SqlCommand codeCommand = new SqlCommand(
                        "SELECT ServiceCode FROM Services WHERE ServiceId = @ServiceId AND IsActive = 1",
                        connection, transaction))
                    {
                        codeCommand.Parameters.AddWithValue("@ServiceId", serviceId);
                        object codeValue = codeCommand.ExecuteScalar();
                        if (codeValue == null)
                        {
                            throw new InvalidOperationException("Таңдалған қызмет белсенді емес.");
                        }
                        serviceCode = Convert.ToString(codeValue);
                    }

                    int nextNumber = 1;
                    using (SqlCommand maxCommand = new SqlCommand(
                        @"SELECT ISNULL(MAX(CAST(RIGHT(TicketNumber, 3) AS INT)), 0) + 1
                          FROM QueueTickets WITH (UPDLOCK, HOLDLOCK)
                          WHERE ServiceId = @ServiceId AND TicketDate = CONVERT(date, GETDATE())",
                        connection, transaction))
                    {
                        maxCommand.Parameters.AddWithValue("@ServiceId", serviceId);
                        nextNumber = Convert.ToInt32(maxCommand.ExecuteScalar());
                    }

                    string ticketNumber = serviceCode + "-" + nextNumber.ToString("000");

                    using (SqlCommand insert = new SqlCommand(
                        @"INSERT INTO QueueTickets
                            (TicketNumber, CustomerId, ServiceId, CreatedAt, Status, ProductInfo, Comment)
                          VALUES
                            (@TicketNumber, @CustomerId, @ServiceId, GETDATE(), @Status, @ProductInfo, @Comment)",
                        connection, transaction))
                    {
                        insert.Parameters.AddWithValue("@TicketNumber", ticketNumber);
                        insert.Parameters.AddWithValue("@CustomerId", customerId);
                        insert.Parameters.AddWithValue("@ServiceId", serviceId);
                        insert.Parameters.AddWithValue("@Status", StatusWaiting);
                        insert.Parameters.AddWithValue("@ProductInfo", (object)productInfo ?? DBNull.Value);
                        insert.Parameters.AddWithValue("@Comment", (object)comment ?? DBNull.Value);
                        insert.ExecuteNonQuery();
                    }

                    transaction.Commit();
                    return ticketNumber;
                }
                catch
                {
                    transaction.Rollback();
                    throw;
                }
            }
        }

        public static DataRow GetTicketByNumber(string ticketNumber)
        {
            DataTable table = Database.Table(
                @"SELECT TOP 1 qt.TicketId, qt.TicketNumber, qt.Status, qt.CreatedAt, qt.CalledAt,
                         qt.ProductInfo, c.FullName, s.ServiceName, sw.WindowNumber
                  FROM QueueTickets qt
                  INNER JOIN Customers c ON c.CustomerId = qt.CustomerId
                  INNER JOIN Services s ON s.ServiceId = qt.ServiceId
                  LEFT JOIN ServiceWindows sw ON sw.WindowId = qt.WindowId
                  WHERE qt.TicketNumber = @TicketNumber AND qt.TicketDate = CONVERT(date, GETDATE())
                  ORDER BY qt.TicketId DESC",
                Database.Param("@TicketNumber", ticketNumber));
            return table.Rows.Count == 0 ? null : table.Rows[0];
        }

        public static DataTable WaitingForService(int serviceId)
        {
            return Database.Table(
                @"SELECT qt.TicketId, qt.TicketNumber, c.FullName, s.ServiceName, qt.CreatedAt, qt.Status,
                         qt.ProductInfo, qt.Comment, sw.WindowNumber
                  FROM QueueTickets qt
                  INNER JOIN Customers c ON c.CustomerId = qt.CustomerId
                  INNER JOIN Services s ON s.ServiceId = qt.ServiceId
                  LEFT JOIN ServiceWindows sw ON sw.WindowId = qt.WindowId
                  WHERE qt.ServiceId = @ServiceId
                    AND qt.TicketDate = CONVERT(date, GETDATE())
                    AND qt.Status IN (N'Күтуде', N'Шақырылды', N'Қызмет көрсетілуде')
                  ORDER BY
                    CASE qt.Status
                        WHEN N'Қызмет көрсетілуде' THEN 0
                        WHEN N'Шақырылды' THEN 1
                        ELSE 2
                    END, qt.CreatedAt",
                Database.Param("@ServiceId", serviceId));
        }

        public static DataTable AllTodayForService(int? serviceId)
        {
            string sql = @"SELECT qt.TicketId, qt.TicketNumber, c.FullName, s.ServiceName, qt.CreatedAt,
                                  qt.CalledAt, qt.CompletedAt, qt.Status, sw.WindowNumber, qt.ProductInfo
                           FROM QueueTickets qt
                           INNER JOIN Customers c ON c.CustomerId = qt.CustomerId
                           INNER JOIN Services s ON s.ServiceId = qt.ServiceId
                           LEFT JOIN ServiceWindows sw ON sw.WindowId = qt.WindowId
                           WHERE qt.TicketDate = CONVERT(date, GETDATE())";
            if (serviceId.HasValue)
            {
                sql += " AND qt.ServiceId = @ServiceId";
                sql += " ORDER BY qt.CreatedAt DESC";
                return Database.Table(sql, Database.Param("@ServiceId", serviceId.Value));
            }
            sql += " ORDER BY qt.CreatedAt DESC";
            return Database.Table(sql);
        }

        public static void UpdateStatus(int ticketId, string status, int? windowId)
        {
            string sql = @"UPDATE QueueTickets
                           SET Status = @Status,
                               CalledAt = CASE WHEN @Status IN (N'Шақырылды', N'Қызмет көрсетілуде') AND CalledAt IS NULL THEN GETDATE() ELSE CalledAt END,
                               CompletedAt = CASE WHEN @Status IN (N'Аяқталды', N'Келмеді', N'Болдырылмады') THEN GETDATE() ELSE CompletedAt END,
                               WindowId = CASE WHEN @WindowId IS NULL THEN WindowId ELSE @WindowId END
                           WHERE TicketId = @TicketId";
            Database.Execute(
                sql,
                Database.Param("@Status", status),
                Database.Param("@WindowId", (object)windowId ?? DBNull.Value),
                Database.Param("@TicketId", ticketId));
        }

        public static int? CallNext(int serviceId, int windowId)
        {
            object id = Database.Scalar(
                @"SELECT TOP 1 TicketId
                  FROM QueueTickets
                  WHERE ServiceId = @ServiceId
                    AND TicketDate = CONVERT(date, GETDATE())
                    AND Status = N'Күтуде'
                  ORDER BY CreatedAt",
                Database.Param("@ServiceId", serviceId));

            if (id == null || id == DBNull.Value)
            {
                return null;
            }

            int ticketId = Convert.ToInt32(id);
            UpdateStatus(ticketId, StatusCalled, windowId);
            return ticketId;
        }
    }
}
