using System;
using System.Configuration;
using System.Data;
using System.Globalization;
using System.Threading;
using System.Web.UI;
using System.Web.UI.WebControls;
using GardenPro.Helpers;
using GardenPro.Models;

namespace GardenPro
{
    public partial class Products : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                if (!string.IsNullOrEmpty(Request.QueryString["category"]))
                {
                    string category = Request.QueryString["category"];
                    if (ddlCategory.Items.FindByValue(category) != null)
                    {
                        ddlCategory.SelectedValue = category;
                    }
                }
                if (!string.IsNullOrEmpty(Request.QueryString["q"]))
                {
                    txtSearchCatalog.Text = Request.QueryString["q"];
                }
                BindCards();
            }
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            gvProducts.SelectedIndex = -1;
            gvProducts.PageIndex = 0;
            gvProducts.DataBind();
            dvProduct.DataBind();
            BindCards();
        }

        private void BindCards()
        {
            try
            {
                decimal minPrice;
                decimal maxPrice;
                if (!decimal.TryParse(txtMinPrice.Text, NumberStyles.Number, CultureInfo.InvariantCulture, out minPrice)) minPrice = 0;
                if (!decimal.TryParse(txtMaxPrice.Text, NumberStyles.Number, CultureInfo.InvariantCulture, out maxPrice)) maxPrice = 100000;

                string orderBy = "Name";
                if (ddlSort.SelectedValue == "price_asc") orderBy = "Price ASC";
                else if (ddlSort.SelectedValue == "price_desc") orderBy = "Price DESC";
                else orderBy = "Name ASC";

                DataTable table = Database.Table(
                    @"SELECT ProductId, Name, Category, Price, Stock, Description, ImageUrl, Status
                      FROM Products
                      WHERE Status = N'Белсенді'
                        AND (@Category = '' OR Category = @Category)
                        AND (@Search = '' OR Name LIKE '%' + @Search + '%' OR Description LIKE '%' + @Search + '%')
                        AND Price >= @MinPrice AND Price <= @MaxPrice
                      ORDER BY " + orderBy,
                    Database.Param("@Category", ddlCategory.SelectedValue ?? string.Empty),
                    Database.Param("@Search", (txtSearchCatalog.Text ?? string.Empty).Trim()),
                    Database.Param("@MinPrice", minPrice),
                    Database.Param("@MaxPrice", maxPrice));

                rptProducts.DataSource = table;
                rptProducts.DataBind();
                pnlNoCards.Visible = table.Rows.Count == 0;
            }
            catch (Exception)
            {
                pnlNoCards.Visible = true;
                pnlNoCards.Controls.Clear();
                pnlNoCards.Controls.Add(new LiteralControl("Дерекқорға қосылу мүмкін болмады. GardenProDB.sql скриптін орындаңыз."));
            }
        }

        protected void rptProducts_ItemCommand(object source, RepeaterCommandEventArgs e)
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

        protected void gvProducts_SelectedIndexChanged(object sender, EventArgs e)
        {
            dvProduct.DataBind();
        }

        protected void btnCalc_Click(object sender, EventArgs e)
        {
            int quantity;
            string raw = (txtCalcQty.Text ?? string.Empty).Trim();
            if (!ValidationHelper.IsPositiveInteger(raw, 1, 9999, out quantity))
            {
                lblCalcError.Text = string.IsNullOrEmpty(raw)
                    ? "Санын енгізіңіз."
                    : "Тек 1-ден үлкен бүтін сан енгізіңіз. 0, теріс сан және бөлшек қабылданбайды.";
                litCalcTotal.Text = "—";
                txtCalcQty.CssClass = "is-invalid";
                return;
            }

            // UpdateProgress көрсетілуі үшін қысқа кідіріс (демонстрация).
            Thread.Sleep(450);

            decimal unit = Convert.ToDecimal(ConfigurationManager.AppSettings["RoseSeedlingPrice"] ?? "7500");
            decimal total = quantity * unit;
            lblCalcError.Text = string.Empty;
            txtCalcQty.CssClass = "is-valid";
            litCalcTotal.Text = string.Format("{0:N0} ₸", total);
        }
    }
}
