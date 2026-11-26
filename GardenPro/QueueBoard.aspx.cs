using System;
using System.Data;
using System.Web.UI;

namespace GardenPro
{
    public partial class QueueBoard : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindBoard();
            }
        }

        protected void tmrBoard_Tick(object sender, EventArgs e)
        {
            BindBoard();
        }

        private void BindBoard()
        {
            litDateTime.Text = DateTime.Now.ToString("dd.MM.yyyy  HH:mm:ss");

            try
            {
                DataTable current = Helpers.Database.Table(
                    @"SELECT TOP 1 qt.TicketNumber, sw.WindowNumber, s.ServiceName
                      FROM QueueTickets qt
                      LEFT JOIN ServiceWindows sw ON sw.WindowId = qt.WindowId
                      INNER JOIN Services s ON s.ServiceId = qt.ServiceId
                      WHERE qt.TicketDate = CONVERT(date, GETDATE())
                        AND qt.Status IN (N'Шақырылды', N'Қызмет көрсетілуде')
                      ORDER BY
                        CASE qt.Status WHEN N'Қызмет көрсетілуде' THEN 0 ELSE 1 END,
                        qt.CalledAt DESC");

                if (current.Rows.Count > 0)
                {
                    litNowTicket.Text = Convert.ToString(current.Rows[0]["TicketNumber"]);
                    object window = current.Rows[0]["WindowNumber"];
                    litNowWindow.Text = window == DBNull.Value ? "—" : Convert.ToString(window);
                }
                else
                {
                    litNowTicket.Text = "—";
                    litNowWindow.Text = "—";
                }

                object waiting = Helpers.Database.Scalar(
                    @"SELECT COUNT(*) FROM QueueTickets
                      WHERE TicketDate = CONVERT(date, GETDATE()) AND Status = N'Күтуде'");
                litWaiting.Text = Convert.ToString(waiting);

                DataTable next = Helpers.Database.Table(
                    @"SELECT TOP 4 qt.TicketNumber, c.FullName, s.ServiceName
                      FROM QueueTickets qt
                      INNER JOIN Customers c ON c.CustomerId = qt.CustomerId
                      INNER JOIN Services s ON s.ServiceId = qt.ServiceId
                      WHERE qt.TicketDate = CONVERT(date, GETDATE()) AND qt.Status = N'Күтуде'
                      ORDER BY qt.CreatedAt");
                rptNext.DataSource = next;
                rptNext.DataBind();
                pnlNoNext.Visible = next.Rows.Count == 0;
            }
            catch
            {
                litNowTicket.Text = "DB";
                litWaiting.Text = "0";
            }
        }
    }
}
