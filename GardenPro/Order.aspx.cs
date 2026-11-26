using System;
using System.Collections.Generic;
using System.Configuration;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;
using GardenPro.Helpers;

namespace GardenPro
{
    public partial class Order : Page
    {
        private decimal UnitPrice { get { return AppDecimal("ProductUnitPrice", 10000); } }
        private decimal GiftPrice { get { return AppDecimal("GiftWrappingPrice", 1000); } }
        private decimal ExpressPrice { get { return AppDecimal("ExpressDeliveryPrice", 2500); } }
        private decimal SmsPrice { get { return AppDecimal("SmsNotificationPrice", 200); } }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                txtOrderDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
                txtQuantity.Text = "1";
                ApplyFieldBorders();
            }
        }

        protected void btnCalculate_Click(object sender, EventArgs e)
        {
            pnlSuccess.Visible = false;
            if (!Page.IsValid) { ApplyFieldBorders(); return; }
            decimal total;
            if (!TryCalculate(out total)) return;
            FillSummary(total);
        }

        protected void btnSubmit_Click(object sender, EventArgs e)
        {
            pnlSuccess.Visible = false;
            if (!Page.IsValid) { ApplyFieldBorders(); return; }

            decimal total;
            if (!TryCalculate(out total)) return;
            FillSummary(total);

            try
            {
                int customerId = QueueHelper.FindOrCreateCustomer(
                    txtFullName.Text.Trim(),
                    string.Empty,
                    txtPhone.Text.Trim(),
                    txtEmail.Text.Trim());

                Database.Execute(
                    @"INSERT INTO Orders
                        (CustomerId, ProductCategory, Quantity, DeliveryMethod, GiftWrapping, ExpressDelivery, SMSNotification, OrderDate, TotalPrice, Status)
                      VALUES
                        (@CustomerId, @ProductCategory, @Quantity, @DeliveryMethod, @GiftWrapping, @ExpressDelivery, @SMSNotification, @OrderDate, @TotalPrice, N'Жаңа')",
                    Database.Param("@CustomerId", customerId),
                    Database.Param("@ProductCategory", ddlProductCategory.SelectedValue),
                    Database.Param("@Quantity", int.Parse(txtQuantity.Text.Trim(), CultureInfo.InvariantCulture)),
                    Database.Param("@DeliveryMethod", rblDelivery.SelectedValue),
                    Database.Param("@GiftWrapping", chkGift.Checked),
                    Database.Param("@ExpressDelivery", chkExpress.Checked),
                    Database.Param("@SMSNotification", chkSms.Checked),
                    Database.Param("@OrderDate", DateTime.Parse(txtOrderDate.Text)),
                    Database.Param("@TotalPrice", total));

                pnlSuccess.Visible = true;
                lblFormError.Text = string.Empty;
                ApplyFieldBorders();
            }
            catch (Exception)
            {
                lblFormError.Text = "Тапсырысты сақтау мүмкін болмады. SQL Server байланысын тексеріңіз.";
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            txtFullName.Text = txtEmail.Text = txtPhone.Text = string.Empty;
            txtQuantity.Text = "1";
            txtOrderDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            ddlProductCategory.SelectedIndex = 0;
            rblDelivery.ClearSelection();
            chkGift.Checked = chkExpress.Checked = chkSms.Checked = false;
            pnlSuccess.Visible = false;
            lblFormError.Text = string.Empty;
            litSumName.Text = litSumCategory.Text = litSumQty.Text = litSumDelivery.Text = litSumDate.Text = litSumExtras.Text = litSumTotal.Text = "—";
            ClearBorders();
        }

        protected void cvOrderDate_ServerValidate(object source, ServerValidateEventArgs args)
        {
            DateTime date;
            args.IsValid = DateTime.TryParse(args.Value, out date) && ValidationHelper.IsOrderDateValid(date);
        }

        /// <summary>
        /// Практикалық тапсырма формуласы:
        /// Total = Quantity × 10 000 + сыйлық (1 000) + жедел жеткізу (2 500) + SMS (200).
        /// </summary>
        private bool TryCalculate(out decimal total)
        {
            total = 0;
            int quantity;
            if (!ValidationHelper.IsPositiveInteger(txtQuantity.Text, 1, 20, out quantity))
            {
                lblFormError.Text = "Саны 1–20 арасындағы бүтін сан болуы керек.";
                return false;
            }
            if (!ValidationHelper.IsValidEmail(txtEmail.Text) || !ValidationHelper.IsValidPhone(txtPhone.Text) || string.IsNullOrWhiteSpace(txtFullName.Text))
            {
                lblFormError.Text = "Міндетті өрістерді дұрыс толтырыңыз.";
                return false;
            }
            DateTime date;
            if (!DateTime.TryParse(txtOrderDate.Text, out date) || !ValidationHelper.IsOrderDateValid(date))
            {
                lblFormError.Text = "Тапсырыс күні бүгіннен бастап 30 күн ішінде болуы керек.";
                return false;
            }

            total = quantity * UnitPrice;
            if (chkGift.Checked) total += GiftPrice;
            if (chkExpress.Checked) total += ExpressPrice;
            if (chkSms.Checked) total += SmsPrice;
            lblFormError.Text = string.Empty;
            return true;
        }

        private void FillSummary(decimal total)
        {
            litSumName.Text = txtFullName.Text.Trim();
            litSumCategory.Text = ddlProductCategory.SelectedValue;
            litSumQty.Text = txtQuantity.Text.Trim();
            litSumDelivery.Text = rblDelivery.SelectedValue;
            DateTime date;
            litSumDate.Text = DateTime.TryParse(txtOrderDate.Text, out date) ? date.ToString("dd.MM.yyyy") : txtOrderDate.Text;
            List<string> extras = new List<string>();
            if (chkGift.Checked) extras.Add("Сыйлық қаптамасы");
            if (chkExpress.Checked) extras.Add("Жедел жеткізу");
            if (chkSms.Checked) extras.Add("SMS-хабарлама");
            litSumExtras.Text = extras.Count == 0 ? "Жоқ" : string.Join(", ", extras);
            litSumTotal.Text = string.Format("{0:N0} ₸", total);
        }

        private void ApplyFieldBorders()
        {
            SetBorder(txtFullName, !string.IsNullOrWhiteSpace(txtFullName.Text) && txtFullName.Text.Trim().Length >= 3);
            SetBorder(txtEmail, ValidationHelper.IsValidEmail(txtEmail.Text));
            SetBorder(txtPhone, ValidationHelper.IsValidPhone(txtPhone.Text));
            int qtyCheck;
            SetBorder(txtQuantity, ValidationHelper.IsPositiveInteger(txtQuantity.Text, 1, 20, out qtyCheck));
            DateTime date;
            SetBorder(txtOrderDate, DateTime.TryParse(txtOrderDate.Text, out date) && ValidationHelper.IsOrderDateValid(date));
        }

        private void ClearBorders()
        {
            txtFullName.CssClass = txtEmail.CssClass = txtPhone.CssClass = txtQuantity.CssClass = txtOrderDate.CssClass = string.Empty;
        }

        private static void SetBorder(WebControl control, bool ok)
        {
            control.CssClass = ok ? "is-valid" : "is-invalid";
        }

        private static decimal AppDecimal(string key, decimal fallback)
        {
            decimal value;
            return decimal.TryParse(ConfigurationManager.AppSettings[key], NumberStyles.Number, CultureInfo.InvariantCulture, out value)
                ? value : fallback;
        }
    }
}
