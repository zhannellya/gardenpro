<%@ Page Title="Кіру" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="GardenPro.Login" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <h1>Жүйеге кіру</h1>
            <p>Әкімші мен оператор панеліне кіру үшін логин мен құпиясөзді енгізіңіз.</p>
        </div>
    </div>
    <section class="section">
        <div class="container" style="max-width:480px;">
            <div class="form-card">
                <asp:Label ID="lblError" runat="server" CssClass="error-box" Visible="false" />
                <asp:Label runat="server" AssociatedControlID="txtLogin" Text="Логин" />
                <asp:TextBox ID="txtLogin" runat="server" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtLogin" ErrorMessage="Логинді енгізіңіз." Display="Dynamic" CssClass="field-error" />
                <div style="height:12px;"></div>
                <asp:Label runat="server" AssociatedControlID="txtPassword" Text="Құпиясөз" />
                <asp:TextBox ID="txtPassword" runat="server" TextMode="Password" />
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPassword" ErrorMessage="Құпиясөзді енгізіңіз." Display="Dynamic" CssClass="field-error" />
                <asp:Button ID="btnLogin" runat="server" Text="Кіру" CssClass="btn btn-primary btn-block" style="margin-top:18px;" OnClick="btnLogin_Click" />
                <p class="stock" style="margin-top:16px;">
                    Әкімші: <code>admin</code> / <code>GardenPro2026!</code><br />
                    Оператор A: <code>operatorA</code> / <code>Operator123!</code>
                </p>
            </div>
        </div>
    </section>
</asp:Content>
