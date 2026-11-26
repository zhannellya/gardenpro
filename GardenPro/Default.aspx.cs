using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using GardenPro.Helpers;
using GardenPro.Models;

namespace GardenPro
{
    public partial class Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindPopular();
                BindReviews();
            }
        }

        private void BindPopular()
        {
            try
            {
                DataTable table = Database.Table(
                    @"SELECT TOP 4 ProductId, Name, Category, Price, Stock, Description, ImageUrl
                      FROM Products
                      WHERE Status = N'Белсенді'
                      ORDER BY Stock DESC, ProductId");
                rptPopular.DataSource = table;
                rptPopular.DataBind();
            }
            catch (Exception)
            {
                litPopularError.Text = "<div class='error-box'>Дерекқорға қосылу мүмкін болмады. Database/GardenProDB.sql скриптін орындап, Web.config байланыс жолын тексеріңіз.</div>";
            }
        }

        private void BindReviews()
        {
            try
            {
                rptReviews.DataSource = Database.Table(
                    "SELECT AuthorName, City, Rating, Comment FROM Reviews WHERE IsVisible = 1");
                rptReviews.DataBind();
            }
            catch
            {
                // Пікірлер міндетті емес — бет ашыла береді.
            }
        }

        protected void rptPopular_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            if (e.CommandName == "AddToCart")
            {
                AddProductToCart(Convert.ToInt32(e.CommandArgument));
            }
        }

        private void AddProductToCart(int productId)
        {
            DataTable table = Database.Table(
                "SELECT ProductId, Name, Price, ImageUrl FROM Products WHERE ProductId = @Id",
                Database.Param("@Id", productId));
            if (table.Rows.Count == 0) return;
            DataRow row = table.Rows[0];
            CartHelper.Add(Session, new CartItem
            {
                ProductId = productId,
                Name = Convert.ToString(row["Name"]),
                Price = Convert.ToDecimal(row["Price"]),
                Quantity = 1,
                ImageUrl = Convert.ToString(row["ImageUrl"])
            });
            Response.Redirect(Request.RawUrl);
        }

        protected string Stars(int rating)
        {
            return new string('★', rating) + new string('☆', Math.Max(0, 5 - rating));
        }
    }
}
