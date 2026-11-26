using System;
using System.Web.UI;
using GardenPro.Helpers;

namespace GardenPro
{
    public partial class Contact : Page
    {
        protected void btnSend_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            try
            {
                Database.Execute(
                    @"INSERT INTO ContactMessages (FullName, Email, Phone, Subject, Body)
                      VALUES (@FullName, @Email, @Phone, @Subject, @Body)",
                    Database.Param("@FullName", txtName.Text.Trim()),
                    Database.Param("@Email", txtEmail.Text.Trim()),
                    Database.Param("@Phone", txtPhone.Text.Trim()),
                    Database.Param("@Subject", txtSubject.Text.Trim()),
                    Database.Param("@Body", txtBody.Text.Trim()));
                pnlSuccess.Visible = true;
                txtName.Text = txtEmail.Text = txtPhone.Text = txtSubject.Text = txtBody.Text = string.Empty;
                lblError.Text = string.Empty;
            }
            catch
            {
                lblError.Text = "Хабарламаны сақтау мүмкін болмады. SQL Server байланысын тексеріңіз.";
            }
        }
    }
}
