using System;
using System.Data;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;
using GardenPro.Helpers;

namespace GardenPro
{
    public partial class Admin : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            AuthHelper.RequireAdmin(this);
            if (!IsPostBack)
            {
                txtOrderFrom.Text = DateTime.Today.AddDays(-14).ToString("yyyy-MM-dd");
                txtOrderTo.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtQueueDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                try
                {
                    BindLookups();
                    BindDashboard();
                    BindAllLists();
                }
                catch (Exception)
                {
                    ShowError("Дерекқорға қосылу мүмкін болмады. Database/GardenProDB.sql скриптін орындап, Web.config байланыс жолын тексеріңіз.");
                }
            }
        }

        protected void Menu_Click(object sender, EventArgs e)
        {
            LinkButton button = (LinkButton)sender;
            int index;
            int.TryParse(button.CommandArgument, out index);
            mvAdmin.ActiveViewIndex = index;
            lblAdminMsg.Text = string.Empty;
            if (index == 0) BindDashboard();
        }

        private void BindLookups()
        {
            DataTable categories = Database.Table("SELECT CategoryId, Name FROM Categories WHERE IsActive = 1 ORDER BY Name");
            ddlPCategory.DataSource = categories;
            ddlPCategory.DataTextField = "Name";
            ddlPCategory.DataValueField = "Name";
            ddlPCategory.DataBind();

            DataTable services = Database.Table("SELECT ServiceId, ServiceName FROM Services ORDER BY ServiceCode");
            ddlOpService.DataSource = services;
            ddlOpService.DataTextField = "ServiceName";
            ddlOpService.DataValueField = "ServiceId";
            ddlOpService.DataBind();
            ddlOpService.Items.Insert(0, new ListItem("—", ""));

            ddlWinService.DataSource = services;
            ddlWinService.DataTextField = "ServiceName";
            ddlWinService.DataValueField = "ServiceId";
            ddlWinService.DataBind();

            ddlQueueService.DataSource = services;
            ddlQueueService.DataTextField = "ServiceName";
            ddlQueueService.DataValueField = "ServiceId";
            ddlQueueService.DataBind();
            ddlQueueService.Items.Insert(0, new ListItem("Барлығы", ""));
        }

        private void BindAllLists()
        {
            BindProducts();
            BindCategories();
            BindServices();
            BindOperators();
            BindWindows();
            BindOrders();
            BindQueue();
        }

        private void BindDashboard()
        {
            litTotalOrders.Text = Convert.ToString(Database.Scalar("SELECT COUNT(*) FROM Orders"));
            litTotalProducts.Text = Convert.ToString(Database.Scalar("SELECT COUNT(*) FROM Products"));
            litWaiting.Text = Convert.ToString(Database.Scalar(
                "SELECT COUNT(*) FROM QueueTickets WHERE Status = N'Күтуде' AND TicketDate = CONVERT(date, GETDATE())"));
            litCompletedOrders.Text = Convert.ToString(Database.Scalar("SELECT COUNT(*) FROM Orders WHERE Status = N'Аяқталды'"));
            litTodayOrders.Text = Convert.ToString(Database.Scalar("SELECT COUNT(*) FROM Orders WHERE CAST(CreatedAt AS DATE) = CONVERT(date, GETDATE())"));
            object revenue = Database.Scalar("SELECT ISNULL(SUM(TotalPrice),0) FROM Orders WHERE CAST(CreatedAt AS DATE) = CONVERT(date, GETDATE())");
            litTodayRevenue.Text = string.Format("{0:N0} ₸", revenue);
            litTodayQueue.Text = Convert.ToString(Database.Scalar("SELECT COUNT(*) FROM QueueTickets WHERE TicketDate = CONVERT(date, GETDATE())"));
            litTodayDone.Text = Convert.ToString(Database.Scalar(
                "SELECT COUNT(*) FROM QueueTickets WHERE TicketDate = CONVERT(date, GETDATE()) AND Status = N'Аяқталды'"));
        }

        private void BindProducts()
        {
            gvAdminProducts.DataSource = Database.Table(
                "SELECT ProductId, Name, Category, Price, Stock, Description, ImageUrl, Status FROM Products ORDER BY ProductId");
            gvAdminProducts.DataBind();
        }

        protected void btnSaveProduct_Click(object sender, EventArgs e)
        {
            decimal price;
            int stock;
            if (string.IsNullOrWhiteSpace(txtPName.Text) ||
                !decimal.TryParse(txtPPrice.Text, NumberStyles.Number, CultureInfo.InvariantCulture, out price) ||
                !int.TryParse(txtPStock.Text, out stock))
            {
                ShowError("Атауы, бағасы және қорын дұрыс енгізіңіз.");
                return;
            }

            int productId;
            int.TryParse(hfProductId.Value, out productId);
            if (productId > 0)
            {
                Database.Execute(
                    @"UPDATE Products SET Name=@Name, Category=@Category, Price=@Price, Stock=@Stock,
                      Description=@Description, ImageUrl=@ImageUrl, Status=@Status WHERE ProductId=@Id",
                    Database.Param("@Name", txtPName.Text.Trim()),
                    Database.Param("@Category", ddlPCategory.SelectedValue),
                    Database.Param("@Price", price),
                    Database.Param("@Stock", stock),
                    Database.Param("@Description", txtPDesc.Text.Trim()),
                    Database.Param("@ImageUrl", txtPImage.Text.Trim()),
                    Database.Param("@Status", ddlPStatus.SelectedValue),
                    Database.Param("@Id", productId));
                ShowOk("Тауар жаңартылды.");
            }
            else
            {
                Database.Execute(
                    @"INSERT INTO Products (Name, Category, Price, Stock, Description, ImageUrl, Status)
                      VALUES (@Name, @Category, @Price, @Stock, @Description, @ImageUrl, @Status)",
                    Database.Param("@Name", txtPName.Text.Trim()),
                    Database.Param("@Category", ddlPCategory.SelectedValue),
                    Database.Param("@Price", price),
                    Database.Param("@Stock", stock),
                    Database.Param("@Description", txtPDesc.Text.Trim()),
                    Database.Param("@ImageUrl", txtPImage.Text.Trim()),
                    Database.Param("@Status", ddlPStatus.SelectedValue));
                ShowOk("Жаңа тауар қосылды.");
            }
            ClearProductForm();
            BindProducts();
        }

        protected void btnCancelProduct_Click(object sender, EventArgs e)
        {
            ClearProductForm();
        }

        protected void gvAdminProducts_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id;
            if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;
            if (e.CommandName == "DeleteItem")
            {
                Database.Execute("DELETE FROM Products WHERE ProductId = @Id", Database.Param("@Id", id));
                ShowOk("Тауар жойылды.");
                BindProducts();
            }
            else if (e.CommandName == "EditItem")
            {
                DataTable table = Database.Table("SELECT ProductId, Name, Category, Price, Stock, Description, ImageUrl, Status FROM Products WHERE ProductId=@Id", Database.Param("@Id", id));
                if (table.Rows.Count == 0) return;
                DataRow row = table.Rows[0];
                hfProductId.Value = id.ToString();
                txtPName.Text = Convert.ToString(row["Name"]);
                if (ddlPCategory.Items.FindByValue(Convert.ToString(row["Category"])) != null)
                    ddlPCategory.SelectedValue = Convert.ToString(row["Category"]);
                txtPPrice.Text = Convert.ToString(row["Price"], CultureInfo.InvariantCulture);
                txtPStock.Text = Convert.ToString(row["Stock"]);
                txtPDesc.Text = Convert.ToString(row["Description"]);
                txtPImage.Text = Convert.ToString(row["ImageUrl"]);
                ddlPStatus.SelectedValue = Convert.ToString(row["Status"]);
            }
        }

        private void ClearProductForm()
        {
            hfProductId.Value = string.Empty;
            txtPName.Text = txtPPrice.Text = txtPStock.Text = txtPDesc.Text = string.Empty;
            txtPImage.Text = "~/Images/products/tulip.jpg";
        }

        private void BindCategories()
        {
            gvCategories.DataSource = Database.Table("SELECT CategoryId, Name, Description FROM Categories ORDER BY Name");
            gvCategories.DataBind();
        }

        protected void btnAddCategory_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtCatName.Text)) { ShowError("Санат атауын енгізіңіз."); return; }
            Database.Execute(
                "INSERT INTO Categories (Name, Description, IsActive) VALUES (@Name, @Description, 1)",
                Database.Param("@Name", txtCatName.Text.Trim()),
                Database.Param("@Description", txtCatDesc.Text.Trim()));
            txtCatName.Text = txtCatDesc.Text = string.Empty;
            BindLookups();
            BindCategories();
            ShowOk("Санат қосылды.");
        }

        protected void gvCategories_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int id = Convert.ToInt32(gvCategories.DataKeys[e.RowIndex].Value);
            Database.Execute("DELETE FROM Categories WHERE CategoryId=@Id", Database.Param("@Id", id));
            BindLookups();
            BindCategories();
        }

        private void BindServices()
        {
            gvServices.DataSource = Database.Table("SELECT ServiceId, ServiceCode, ServiceName, IsActive FROM Services ORDER BY ServiceCode");
            gvServices.DataBind();
        }

        protected void btnAddService_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtSvcCode.Text) || string.IsNullOrWhiteSpace(txtSvcName.Text))
            {
                ShowError("Қызмет коды мен атауын енгізіңіз.");
                return;
            }
            Database.Execute(
                "INSERT INTO Services (ServiceCode, ServiceName, IsActive) VALUES (@Code, @Name, 1)",
                Database.Param("@Code", txtSvcCode.Text.Trim().ToUpperInvariant()),
                Database.Param("@Name", txtSvcName.Text.Trim()));
            txtSvcCode.Text = txtSvcName.Text = string.Empty;
            BindLookups();
            BindServices();
            ShowOk("Қызмет қосылды.");
        }

        protected void gvServices_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Toggle") return;
            Database.Execute("UPDATE Services SET IsActive = CASE WHEN IsActive=1 THEN 0 ELSE 1 END WHERE ServiceId=@Id",
                Database.Param("@Id", Convert.ToInt32(e.CommandArgument)));
            BindServices();
        }

        private void BindOperators()
        {
            gvOperators.DataSource = Database.Table(
                @"SELECT o.OperatorId, o.FullName, o.Login, o.Role, s.ServiceName
                  FROM Operators o
                  LEFT JOIN Services s ON s.ServiceId = o.ServiceId
                  ORDER BY o.OperatorId");
            gvOperators.DataBind();
        }

        protected void btnAddOperator_Click(object sender, EventArgs e)
        {
            if (string.IsNullOrWhiteSpace(txtOpName.Text) || string.IsNullOrWhiteSpace(txtOpLogin.Text) || string.IsNullOrWhiteSpace(txtOpPassword.Text))
            {
                ShowError("Аты-жөні, логин және құпиясөз міндетті.");
                return;
            }
            object serviceId = string.IsNullOrEmpty(ddlOpService.SelectedValue) ? (object)DBNull.Value : (object)int.Parse(ddlOpService.SelectedValue);
            Database.Execute(
                @"INSERT INTO Operators (FullName, Login, PasswordHash, ServiceId, Role, IsActive)
                  VALUES (@FullName, @Login, @PasswordHash, @ServiceId, @Role, 1)",
                Database.Param("@FullName", txtOpName.Text.Trim()),
                Database.Param("@Login", txtOpLogin.Text.Trim()),
                Database.Param("@PasswordHash", PasswordHasher.HashPassword(txtOpPassword.Text)),
                Database.Param("@ServiceId", serviceId),
                Database.Param("@Role", ddlOpRole.SelectedValue));
            txtOpName.Text = txtOpLogin.Text = txtOpPassword.Text = string.Empty;
            BindOperators();
            ShowOk("Оператор қосылды. Құпиясөз хэшпен сақталды.");
        }

        protected void gvOperators_RowDeleting(object sender, GridViewDeleteEventArgs e)
        {
            int id = Convert.ToInt32(gvOperators.DataKeys[e.RowIndex].Value);
            Database.Execute("DELETE FROM Operators WHERE OperatorId=@Id", Database.Param("@Id", id));
            BindOperators();
        }

        private void BindWindows()
        {
            gvWindows.DataSource = Database.Table(
                @"SELECT w.WindowId, w.WindowNumber, s.ServiceName, w.IsActive
                  FROM ServiceWindows w
                  INNER JOIN Services s ON s.ServiceId = w.ServiceId
                  ORDER BY w.WindowNumber");
            gvWindows.DataBind();
        }

        protected void btnAddWindow_Click(object sender, EventArgs e)
        {
            int number;
            if (!int.TryParse(txtWinNumber.Text, out number)) { ShowError("Терезе нөмірін енгізіңіз."); return; }
            Database.Execute(
                "INSERT INTO ServiceWindows (WindowNumber, ServiceId, IsActive) VALUES (@Number, @ServiceId, 1)",
                Database.Param("@Number", number),
                Database.Param("@ServiceId", int.Parse(ddlWinService.SelectedValue)));
            txtWinNumber.Text = string.Empty;
            BindWindows();
            ShowOk("Терезе қосылды.");
        }

        protected void gvWindows_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Toggle") return;
            Database.Execute("UPDATE ServiceWindows SET IsActive = CASE WHEN IsActive=1 THEN 0 ELSE 1 END WHERE WindowId=@Id",
                Database.Param("@Id", Convert.ToInt32(e.CommandArgument)));
            BindWindows();
        }

        private void BindOrders()
        {
            DateTime from;
            DateTime to;
            if (!DateTime.TryParse(txtOrderFrom.Text, out from)) from = DateTime.Today.AddDays(-30);
            if (!DateTime.TryParse(txtOrderTo.Text, out to)) to = DateTime.Today;
            gvOrders.DataSource = Database.Table(
                @"SELECT o.OrderId, c.FullName, o.ProductCategory, o.Quantity, o.DeliveryMethod, o.OrderDate, o.TotalPrice, o.Status
                  FROM Orders o
                  INNER JOIN Customers c ON c.CustomerId = o.CustomerId
                  WHERE o.OrderDate BETWEEN @From AND @To
                    AND (@Status = '' OR o.Status = @Status)
                  ORDER BY o.OrderId DESC",
                Database.Param("@From", from.Date),
                Database.Param("@To", to.Date),
                Database.Param("@Status", ddlOrderStatus.SelectedValue ?? string.Empty));
            gvOrders.DataBind();
        }

        protected void btnFilterOrders_Click(object sender, EventArgs e)
        {
            gvOrders.PageIndex = 0;
            BindOrders();
        }

        protected void gvOrders_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvOrders.PageIndex = e.NewPageIndex;
            BindOrders();
        }

        private void BindQueue()
        {
            DateTime date;
            if (!DateTime.TryParse(txtQueueDate.Text, out date)) date = DateTime.Today;
            string sql = @"SELECT qt.TicketNumber, c.FullName, s.ServiceName, qt.CreatedAt, qt.Status, sw.WindowNumber
                           FROM QueueTickets qt
                           INNER JOIN Customers c ON c.CustomerId = qt.CustomerId
                           INNER JOIN Services s ON s.ServiceId = qt.ServiceId
                           LEFT JOIN ServiceWindows sw ON sw.WindowId = qt.WindowId
                           WHERE qt.TicketDate = @Date";
            if (!string.IsNullOrEmpty(ddlQueueService.SelectedValue))
            {
                sql += " AND qt.ServiceId = @ServiceId";
            }
            sql += " ORDER BY qt.CreatedAt DESC";

            DataTable table = string.IsNullOrEmpty(ddlQueueService.SelectedValue)
                ? Database.Table(sql, Database.Param("@Date", date.Date))
                : Database.Table(sql, Database.Param("@Date", date.Date), Database.Param("@ServiceId", int.Parse(ddlQueueService.SelectedValue)));
            gvAdminQueue.DataSource = table;
            gvAdminQueue.DataBind();
        }

        protected void btnFilterQueue_Click(object sender, EventArgs e)
        {
            gvAdminQueue.PageIndex = 0;
            BindQueue();
        }

        protected void gvAdminQueue_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvAdminQueue.PageIndex = e.NewPageIndex;
            BindQueue();
        }

        private void ShowOk(string text)
        {
            lblAdminMsg.CssClass = "success-box";
            lblAdminMsg.Text = text;
        }

        private void ShowError(string text)
        {
            lblAdminMsg.CssClass = "error-box";
            lblAdminMsg.Text = text;
        }
    }
}
