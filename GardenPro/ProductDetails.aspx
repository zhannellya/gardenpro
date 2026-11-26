<%@ Page Title="Тауар туралы" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="ProductDetails.aspx.cs" Inherits="GardenPro.ProductDetails" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <a href="<%= ResolveUrl("~/Products.aspx") %>">← Каталогқа қайту</a>
            <h1><asp:Literal ID="litTitle" runat="server" /></h1>
        </div>
    </div>
    <section class="section">
        <div class="container">
            <asp:Panel ID="pnlMissing" runat="server" Visible="false" CssClass="error-box">Тауар табылмады.</asp:Panel>
            <asp:Panel ID="pnlProduct" runat="server" CssClass="product-details">
                <asp:Image ID="imgProduct" runat="server" />
                <div class="info">
                    <span class="badge"><asp:Literal ID="litCategory" runat="server" /></span>
                    <h2><asp:Literal ID="litName" runat="server" /></h2>
                    <div class="price"><asp:Literal ID="litPrice" runat="server" /></div>
                    <div class="stock">Қор: <asp:Literal ID="litStock" runat="server" /> дана</div>
                    <p><asp:Literal ID="litDescription" runat="server" /></p>
                    <asp:Button ID="btnAdd" runat="server" Text="Себетке қосу" CssClass="btn btn-primary" OnClick="btnAdd_Click" />
                    <a class="btn btn-outline" href="<%= ResolveUrl("~/Order.aspx") %>">Тапсырыс беру</a>
                </div>
            </asp:Panel>
        </div>
    </section>
</asp:Content>
