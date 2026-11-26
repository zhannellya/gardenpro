using System;
using System.Data;
using System.Web.UI;
using GardenPro.Helpers;

namespace GardenPro
{
    public partial class QueuePage : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int serviceId = MapService(ddlService.SelectedValue);
            if (serviceId <= 0)
            {
                lblError.Text = "Қызметті таңдаңыз.";
                return;
            }

            try
            {
                int customerId = QueueHelper.FindOrCreateCustomer(
                    txtFullName.Text.Trim(),
                    txtIin.Text.Trim(),
                    txtPhone.Text.Trim(),
                    txtEmail.Text.Trim());

                string ticketNumber = QueueHelper.CreateTicket(
                    customerId,
                    serviceId,
                    txtProductInfo.Text.Trim(),
                    txtComment.Text.Trim());

                DataRow ticket = QueueHelper.GetTicketByNumber(ticketNumber);
                pnlTicket.Visible = true;
                litNumber.Text = ticketNumber;
                litName.Text = txtFullName.Text.Trim();
                litService.Text = ticket == null ? ddlService.SelectedItem.Text : Convert.ToString(ticket["ServiceName"]);
                litTime.Text = ticket == null ? DateTime.Now.ToString("dd.MM.yyyy HH:mm") : Convert.ToDateTime(ticket["CreatedAt"]).ToString("dd.MM.yyyy HH:mm");
                litStatus.Text = ticket == null ? QueueHelper.StatusWaiting : Convert.ToString(ticket["Status"]);
                lblError.Text = string.Empty;
            }
            catch (Exception)
            {
                lblError.Text = "Кезек нөмірін сақтау мүмкін болмады. SQL Server байланысын тексеріңіз.";
            }
        }

        private static int MapService(string value)
        {
            if (value == "1" || value == "1b") return 1;
            if (value == "2") return 2;
            if (value == "3") return 3;
            if (value == "4") return 4;
            return 0;
        }
    }
}
