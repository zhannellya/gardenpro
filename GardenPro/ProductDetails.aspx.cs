using System;
using System.Data;
using System.Web.UI;
using GardenPro.Helpers;
using GardenPro.Models;

namespace GardenPro
{
    public partial class ProductDetails : Page
    {
        private int ProductId
        {
            get
            {
                int id;
                int.TryParse(Request.QueryString["id"], out id);
                return id;
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadProduct();
            }
        }

        private void LoadProduct()
        {
            if (ProductId <= 0)
            {
                ShowMissing();
                return;
            }

            DataTable table = Database.Table(
                @"SELECT ProductId, Name, Category, Price, Stock, Description, ImageUrl, Status
                  FROM Products WHERE ProductId = @Id",
                Database.Param("@Id", ProductId));

            if (table.Rows.Count == 0)
            {
                ShowMissing();
                return;
            }

            DataRow row = table.Rows[0];
            litTitle.Text = Convert.ToString(row["Name"]);
            litName.Text = Convert.ToString(row["Name"]);
            litCategory.Text = Convert.ToString(row["Category"]);
            litPrice.Text = string.Format("{0:N0} ₸", row["Price"]);
            litStock.Text = Convert.ToString(row["Stock"]);
            litDescription.Text = Convert.ToString(row["Description"]);
            imgProduct.ImageUrl = Convert.ToString(row["ImageUrl"]);
            imgProduct.AlternateText = Convert.ToString(row["Name"]);
            ViewState["ProductName"] = Convert.ToString(row["Name"]);
            ViewState["ProductPrice"] = Convert.ToDecimal(row["Price"]);
            ViewState["ProductImage"] = Convert.ToString(row["ImageUrl"]);
        }

        private void ShowMissing()
        {
            pnlMissing.Visible = true;
            pnlProduct.Visible = false;
        }

        protected void btnAdd_Click(object sender, EventArgs e)
        {
            if (ProductId <= 0) return;
            CartHelper.Add(Session, new CartItem
            {
                ProductId = ProductId,
                Name = Convert.ToString(ViewState["ProductName"]),
                Price = Convert.ToDecimal(ViewState["ProductPrice"]),
                Quantity = 1,
                ImageUrl = Convert.ToString(ViewState["ProductImage"])
            });
            Response.Redirect(Request.RawUrl);
        }
    }
}
