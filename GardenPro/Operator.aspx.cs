using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using GardenPro.Helpers;

namespace GardenPro
{
    public partial class Operator : Page
    {
        private int ServiceId
        {
            get
            {
                if (AuthHelper.IsAdmin(Session))
                {
                    object selected = ViewState["AdminServiceId"];
                    return selected == null ? 1 : Convert.ToInt32(selected);
                }
                object value = Session["ServiceId"];
                return value == null ? 0 : Convert.ToInt32(value);
            }
        }

        private int WindowId
        {
            get
            {
                int id;
                return int.TryParse(ddlWindow.SelectedValue, out id) ? id : 0;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireOperator(this);
            if (!IsPostBack)
            {
                litOperator.Text = Convert.ToString(Session["FullName"]);
                BindWindows();
                BindQueue();
            }
        }

        private void BindWindows()
        {
            DataTable windows;
            if (AuthHelper.IsAdmin(Session))
            {
                windows = Database.Table("SELECT WindowId, WindowNumber, ServiceId FROM ServiceWindows WHERE IsActive = 1 ORDER BY WindowNumber");
            }
            else
            {
                windows = Database.Table(
                    "SELECT WindowId, WindowNumber, ServiceId FROM ServiceWindows WHERE IsActive = 1 AND ServiceId = @ServiceId ORDER BY WindowNumber",
                    Database.Param("@ServiceId", ServiceId));
            }

            ddlWindow.DataSource = windows;
            ddlWindow.DataTextField = "WindowNumber";
            ddlWindow.DataValueField = "WindowId";
            ddlWindow.DataBind();

            object sessionWindow = Session["WindowId"];
            if (sessionWindow != null && ddlWindow.Items.FindByValue(Convert.ToString(sessionWindow)) != null)
            {
                ddlWindow.SelectedValue = Convert.ToString(sessionWindow);
            }

            object serviceName = Database.Scalar(
                "SELECT ServiceName FROM Services WHERE ServiceId = @Id",
                Database.Param("@Id", CurrentServiceId()));
            litService.Text = Convert.ToString(serviceName);
        }

        private int CurrentServiceId()
        {
            int windowId = WindowId;
            if (windowId > 0)
            {
                object sid = Database.Scalar("SELECT ServiceId FROM ServiceWindows WHERE WindowId = @Id", Database.Param("@Id", windowId));
                if (sid != null && sid != DBNull.Value) return Convert.ToInt32(sid);
            }
            return ServiceId;
        }

        private void BindQueue()
        {
            int serviceId = CurrentServiceId();
            gvQueue.DataSource = QueueHelper.WaitingForService(serviceId);
            gvQueue.DataBind();
        }

        protected void btnCallNext_Click(object sender, EventArgs e)
        {
            int? ticketId = QueueHelper.CallNext(CurrentServiceId(), WindowId);
            lblMessage.CssClass = ticketId.HasValue ? "success-box" : "error-box";
            lblMessage.Text = ticketId.HasValue ? "Келесі клиент шақырылды." : "Күтіп тұрған клиент жоқ.";
            BindQueue();
        }

        protected void btnRefresh_Click(object sender, EventArgs e)
        {
            BindQueue();
        }

        protected void ddlWindow_SelectedIndexChanged(object sender, EventArgs e)
        {
            Session["WindowId"] = WindowId;
            BindQueue();
            object serviceName = Database.Scalar(
                "SELECT s.ServiceName FROM ServiceWindows w INNER JOIN Services s ON s.ServiceId = w.ServiceId WHERE w.WindowId = @Id",
                Database.Param("@Id", WindowId));
            litService.Text = Convert.ToString(serviceName);
        }

        protected void gvQueue_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int ticketId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out ticketId)) return;

            if (e.CommandName == "Start")
            {
                QueueHelper.UpdateStatus(ticketId, QueueHelper.StatusServing, WindowId);
            }
            else if (e.CommandName == "Complete")
            {
                QueueHelper.UpdateStatus(ticketId, QueueHelper.StatusDone, WindowId);
            }
            else if (e.CommandName == "Absent")
            {
                QueueHelper.UpdateStatus(ticketId, QueueHelper.StatusAbsent, WindowId);
            }
            else if (e.CommandName == "Cancel")
            {
                QueueHelper.UpdateStatus(ticketId, QueueHelper.StatusCancelled, WindowId);
            }

            BindQueue();
        }
    }
}
