namespace GardenPro
{
    public partial class Products
    {
        protected global::System.Web.UI.WebControls.DropDownList ddlCategory;
        protected global::System.Web.UI.WebControls.TextBox txtSearchCatalog;
        protected global::System.Web.UI.WebControls.TextBox txtMinPrice;
        protected global::System.Web.UI.WebControls.TextBox txtMaxPrice;
        protected global::System.Web.UI.WebControls.DropDownList ddlSort;
        protected global::System.Web.UI.WebControls.Button btnFilter;
        protected global::System.Web.UI.WebControls.Repeater rptProducts;
        protected global::System.Web.UI.WebControls.Panel pnlNoCards;
        protected global::System.Web.UI.WebControls.SqlDataSource dsProducts;
        protected global::System.Web.UI.WebControls.GridView gvProducts;
        protected global::System.Web.UI.WebControls.SqlDataSource dsProductDetails;
        protected global::System.Web.UI.WebControls.DetailsView dvProduct;
        protected global::System.Web.UI.UpdatePanel upCalc;
        protected global::System.Web.UI.WebControls.TextBox txtCalcQty;
        protected global::System.Web.UI.WebControls.Label lblCalcError;
        protected global::System.Web.UI.WebControls.Button btnCalc;
        protected global::System.Web.UI.UpdateProgress prgCalc;
        protected global::System.Web.UI.WebControls.Literal litCalcTotal;
    }
}
