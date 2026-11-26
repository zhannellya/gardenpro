using System;
using System.Web.UI;
using GardenPro.Helpers;

namespace GardenPro
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (AuthHelper.IsAdmin(Session))
            {
                Response.Redirect("~/Admin.aspx");
            }
            else if (AuthHelper.IsOperator(Session))
            {
                Response.Redirect("~/Operator.aspx");
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            try
            {
                if (!AuthHelper.TryLogin(txtLogin.Text, txtPassword.Text, Session))
                {
                    lblError.Visible = true;
                    lblError.Text = "Логин немесе құпиясөз қате. Құпиясөздер хэшпен сақталады, ашық мәтін емес.";
                    return;
                }

                string returnUrl = Request.QueryString["returnUrl"];
                if (!string.IsNullOrEmpty(returnUrl) && returnUrl.StartsWith("/") && !returnUrl.StartsWith("//") && returnUrl.IndexOf(".aspx", StringComparison.OrdinalIgnoreCase) >= 0)
                {
                    Response.Redirect(returnUrl);
                    return;
                }

                if (AuthHelper.IsAdmin(Session))
                {
                    Response.Redirect("~/Admin.aspx");
                }
                else
                {
                    Response.Redirect("~/Operator.aspx");
                }
            }
            catch (Exception)
            {
                lblError.Visible = true;
                lblError.Text = "Дерекқорға қосылу мүмкін болмады. GardenProDB.sql скриптін орындаңыз.";
            }
        }
    }
}
