using System;
using GardenPro.Helpers;

namespace GardenPro
{
    public partial class SiteMaster : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            litYear.Text = DateTime.Now.Year.ToString();
            litCartCount.Text = CartHelper.Count(Session).ToString();

            var cart = CartHelper.GetCart(Session);
            rptCart.DataSource = cart;
            rptCart.DataBind();
            pnlCartEmpty.Visible = cart.Count == 0;
            lnkCartOrder.Visible = cart.Count > 0;

            bool loggedIn = AuthHelper.IsAuthenticated(Session);
            lnkLogin.Visible = !loggedIn;
            btnLogout.Visible = loggedIn;
            lblUser.Visible = loggedIn;
            if (loggedIn)
            {
                lblUser.Text = Convert.ToString(Session["FullName"]);
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            string q = (txtSearch.Text ?? string.Empty).Trim();
            Response.Redirect("~/Products.aspx?q=" + Server.UrlEncode(q));
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            AuthHelper.Logout(Session);
            Response.Redirect("~/Default.aspx");
        }

        protected string NavClass(string pageName)
        {
            string current = System.IO.Path.GetFileName(Request.Path);
            return string.Equals(current, pageName, StringComparison.OrdinalIgnoreCase) ? "active" : string.Empty;
        }
    }
}
