<%@ Page Title="Байланыс" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Contact.aspx.cs" Inherits="GardenPro.Contact" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <h1>Байланыс</h1>
            <p>Сұрағыңыз болса, хабарлама қалдырыңыз. Біз жұмыс күндері жауап береміз.</p>
        </div>
    </div>
    <section class="section">
        <div class="container grid-2">
            <div class="form-card">
                <asp:Panel ID="pnlSuccess" runat="server" CssClass="success-box" Visible="false">Хабарламаңыз жіберілді. Рақмет!</asp:Panel>
                <div class="form-grid">
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtName" Text="Аты-жөні" />
                        <asp:TextBox ID="txtName" runat="server" data-validate="name" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtName" ErrorMessage="Аты-жөнін енгізіңіз." Display="Dynamic" CssClass="field-error" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" />
                        <asp:TextBox ID="txtEmail" runat="server" data-validate="email" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Email енгізіңіз." Display="Dynamic" CssClass="field-error" />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationExpression="^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$" ErrorMessage="Email пішімі дұрыс емес." Display="Dynamic" CssClass="field-error" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtPhone" Text="Телефон" />
                        <asp:TextBox ID="txtPhone" runat="server" data-phone-mask="true" data-validate="phone" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtSubject" Text="Тақырып" />
                        <asp:TextBox ID="txtSubject" runat="server" />
                    </div>
                    <div class="full">
                        <asp:Label runat="server" AssociatedControlID="txtBody" Text="Хабарлама" />
                        <asp:TextBox ID="txtBody" runat="server" TextMode="MultiLine" data-validate="required" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtBody" ErrorMessage="Хабарлама жазыңыз." Display="Dynamic" CssClass="field-error" />
                    </div>
                </div>
                <asp:Button ID="btnSend" runat="server" Text="Жіберу" CssClass="btn btn-primary" style="margin-top:14px;" OnClick="btnSend_Click" />
                <asp:Label ID="lblError" runat="server" CssClass="field-error" />
            </div>
            <aside class="panel">
                <h3>GardenPro дүкені</h3>
                <p>Алматы, Абай даңғылы 150</p>
                <p>Телефон: +7 727 123 45 67</p>
                <p>Email: info@gardenpro.kz</p>
                <p>Жұмыс уақыты: дүйсенбі–сенбі, 09:00–19:00</p>
                <p>Электронды кезек пен табло жұмыс уақытында жаңартылады.</p>
            </aside>
        </div>
    </section>
</asp:Content>
