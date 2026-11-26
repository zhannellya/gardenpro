<%@ Page Title="Электронды кезек" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Queue.aspx.cs" Inherits="GardenPro.QueuePage" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <div class="kicker">Кезек</div>
            <h1>Электронды кезек алу</h1>
            <p>Кеңес, тапсырысты алу, қайтару немесе жеткізу мәселесі бойынша нөмір алыңыз. Нөмір күн сайын әр қызмет үшін 001-ден басталады.</p>
        </div>
    </div>
    <section class="section">
        <div class="container grid-2">
            <div class="form-card">
                <asp:ValidationSummary runat="server" CssClass="error-box" ValidationGroup="Queue" HeaderText="Формада қателер бар:" />
                <div class="form-grid">
                    <div class="full">
                        <asp:Label runat="server" AssociatedControlID="txtFullName" Text="Аты-жөні" />
                        <asp:TextBox ID="txtFullName" runat="server" data-validate="name" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" ErrorMessage="Аты-жөнін енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtIin" Text="ЖСН (12 цифр)" />
                        <asp:TextBox ID="txtIin" runat="server" MaxLength="12" data-validate="iin" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtIin" ErrorMessage="ЖСН енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtIin" ValidationExpression="^\d{12}$" ErrorMessage="ЖСН дәл 12 цифрдан тұруы керек." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtPhone" Text="Телефон" />
                        <asp:TextBox ID="txtPhone" runat="server" data-phone-mask="true" data-validate="phone" placeholder="+7 701 123 45 67" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPhone" ErrorMessage="Телефон енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPhone" ValidationExpression="^\+7 7\d{2} \d{3} \d{2} \d{2}$" ErrorMessage="Пішімі: +7 701 123 45 67" Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" />
                        <asp:TextBox ID="txtEmail" runat="server" data-validate="email" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Email енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationExpression="^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$" ErrorMessage="Email пішімі дұрыс емес." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                    </div>
                    <div class="full">
                        <asp:Label runat="server" AssociatedControlID="ddlService" Text="Қызмет түрі" />
                        <asp:DropDownList ID="ddlService" runat="server">
                            <asp:ListItem Value="" Text="Таңдаңыз" />
                            <asp:ListItem Value="1" Text="Гүлдер мен көшеттер бойынша кеңес (A)" />
                            <asp:ListItem Value="1b" Text="Бақша құралдарын таңдау (A)" />
                            <asp:ListItem Value="2" Text="Тапсырысты алып кету (B)" />
                            <asp:ListItem Value="3" Text="Өнімді қайтару (C)" />
                            <asp:ListItem Value="4" Text="Жеткізу мәселелері (D)" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlService" InitialValue="" ErrorMessage="Қызметті таңдаңыз." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                    </div>
                    <div class="full">
                        <asp:Label runat="server" AssociatedControlID="txtProductInfo" Text="Тауар немесе тапсырыс туралы ақпарат" />
                        <asp:TextBox ID="txtProductInfo" runat="server" data-validate="required" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtProductInfo" ErrorMessage="Тауар/тапсырыс туралы жазыңыз." Display="Dynamic" CssClass="field-error" ValidationGroup="Queue" />
                    </div>
                    <div class="full">
                        <asp:Label runat="server" AssociatedControlID="txtComment" Text="Пікір" />
                        <asp:TextBox ID="txtComment" runat="server" TextMode="MultiLine" />
                    </div>
                </div>
                <asp:Button ID="btnSubmit" runat="server" Text="Кезек нөмірін алу" CssClass="btn btn-primary" style="margin-top:16px;" OnClick="btnSubmit_Click" ValidationGroup="Queue" />
                <asp:Label ID="lblError" runat="server" CssClass="field-error" />
            </div>
            <aside>
                <asp:Panel ID="pnlTicket" runat="server" CssClass="summary-box" Visible="false">
                    <div class="kicker" style="color:#c4a35a;">Сіздің нөміріңіз</div>
                    <div class="ticket-xl" style="font-size:4.2rem;"><asp:Literal ID="litNumber" runat="server" /></div>
                    <dl>
                        <dt>Клиент</dt><dd><asp:Literal ID="litName" runat="server" /></dd>
                        <dt>Қызмет</dt><dd><asp:Literal ID="litService" runat="server" /></dd>
                        <dt>Тіркелген уақыты</dt><dd><asp:Literal ID="litTime" runat="server" /></dd>
                        <dt>Қазіргі мәртебесі</dt><dd><asp:Literal ID="litStatus" runat="server" /></dd>
                    </dl>
                    <a class="btn btn-ghost" href="<%= ResolveUrl("~/QueueBoard.aspx") %>">Таблоны ашу</a>
                </asp:Panel>
                <div class="panel" style="margin-top:16px;">
                    <h3>Қызмет кодтары</h3>
                    <p>A — Кеңес беру<br />B — Тапсырысты алу<br />C — Өнімді қайтару<br />D — Жеткізу мәселесі</p>
                </div>
            </aside>
        </div>
    </section>
</asp:Content>
