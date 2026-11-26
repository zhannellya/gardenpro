<%@ Page Title="Тапсырыс беру" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Order.aspx.cs" Inherits="GardenPro.Order" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <div class="kicker">Тапсырыс</div>
            <h1>Тапсырыс беру</h1>
            <p>Бір өнімнің бағасы — 10 000 ₸. Қосымша қызметтер бөлек есептеледі.</p>
        </div>
    </div>
    <section class="section">
        <div class="container grid-2">
            <div class="form-card">
                <asp:Panel ID="pnlSuccess" runat="server" CssClass="success-box" Visible="false">
                    Тапсырысыңыз сәтті қабылданды!
                </asp:Panel>
                <asp:ValidationSummary ID="valSummary" runat="server" CssClass="error-box" HeaderText="Формада қателер бар:" ValidationGroup="Order" />

                <div class="form-grid">
                    <div class="full">
                        <asp:Label runat="server" AssociatedControlID="txtFullName" Text="Клиенттің аты-жөні" />
                        <asp:TextBox ID="txtFullName" runat="server" data-validate="name" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtFullName" ErrorMessage="Аты-жөнін енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" />
                        <asp:TextBox ID="txtEmail" runat="server" TextMode="Email" data-validate="email" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Email енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail"
                            ValidationExpression="^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"
                            ErrorMessage="Email пішімі дұрыс емес." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtPhone" Text="Телефон нөмірі" />
                        <asp:TextBox ID="txtPhone" runat="server" data-phone-mask="true" data-validate="phone" placeholder="+7 701 123 45 67" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtPhone" ErrorMessage="Телефон енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                        <asp:RegularExpressionValidator runat="server" ControlToValidate="txtPhone"
                            ValidationExpression="^\+7 7\d{2} \d{3} \d{2} \d{2}$"
                            ErrorMessage="Қазақстан пішімі: +7 701 123 45 67" Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="ddlProductCategory" Text="Тауар санаты" />
                        <asp:DropDownList ID="ddlProductCategory" runat="server">
                            <asp:ListItem Value="" Text="Таңдаңыз" />
                            <asp:ListItem Value="Гүлдер" Text="Гүлдер" />
                            <asp:ListItem Value="Көшеттер" Text="Көшеттер" />
                            <asp:ListItem Value="Бақша құралдары" Text="Бақша құралдары" />
                            <asp:ListItem Value="Топырақ және тыңайтқыштар" Text="Топырақ және тыңайтқыштар" />
                        </asp:DropDownList>
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="ddlProductCategory" InitialValue="" ErrorMessage="Санатты таңдаңыз." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtQuantity" Text="Тауар саны (1–20)" />
                        <asp:TextBox ID="txtQuantity" runat="server" TextMode="Number" data-validate="qty" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtQuantity" ErrorMessage="Санын енгізіңіз." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                        <asp:RangeValidator runat="server" ControlToValidate="txtQuantity" Type="Integer" MinimumValue="1" MaximumValue="20"
                            ErrorMessage="Саны 1 мен 20 арасындағы бүтін сан болуы керек." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                    </div>
                    <div class="full">
                        <asp:Label runat="server" Text="Жеткізу тәсілі" />
                        <asp:RadioButtonList ID="rblDelivery" runat="server" RepeatDirection="Horizontal">
                            <asp:ListItem Value="Курьер" Text="Курьер" />
                            <asp:ListItem Value="Пошта" Text="Пошта" />
                            <asp:ListItem Value="Өзі алып кету" Text="Өзі алып кету" />
                        </asp:RadioButtonList>
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="rblDelivery" ErrorMessage="Жеткізу тәсілін таңдаңыз." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                    </div>
                    <div class="full checkbox-row">
                        <asp:Label runat="server" Text="Қосымша қызметтер" />
                        <asp:CheckBox ID="chkGift" runat="server" Text="Сыйлық қаптамасы (+1 000 ₸)" />
                        <asp:CheckBox ID="chkExpress" runat="server" Text="Жедел жеткізу (+2 500 ₸)" />
                        <asp:CheckBox ID="chkSms" runat="server" Text="SMS-хабарлама (+200 ₸)" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtOrderDate" Text="Тапсырыс күні" />
                        <asp:TextBox ID="txtOrderDate" runat="server" TextMode="Date" data-validate="date" />
                        <asp:RequiredFieldValidator runat="server" ControlToValidate="txtOrderDate" ErrorMessage="Күнді таңдаңыз." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                        <asp:CustomValidator ID="cvOrderDate" runat="server" ControlToValidate="txtOrderDate"
                            OnServerValidate="cvOrderDate_ServerValidate" ClientValidationFunction="validateOrderDate"
                            ErrorMessage="Күн бүгіннен бастап 30 күн ішінде болуы керек." Display="Dynamic" CssClass="field-error" ValidationGroup="Order" />
                    </div>
                </div>

                <div class="card-actions" style="margin-top:18px;">
                    <asp:Button ID="btnCalculate" runat="server" Text="Құнын есептеу" CssClass="btn btn-outline" OnClick="btnCalculate_Click" ValidationGroup="Order" />
                    <asp:Button ID="btnSubmit" runat="server" Text="Тапсырыс беру" CssClass="btn btn-primary" OnClick="btnSubmit_Click" ValidationGroup="Order" />
                    <asp:Button ID="btnClear" runat="server" Text="Тазарту" CssClass="btn btn-outline" OnClick="btnClear_Click" CausesValidation="false" />
                </div>
                <asp:Label ID="lblFormError" runat="server" CssClass="field-error" />
            </div>

            <aside>
                <div class="summary-box">
                    <h3>Тапсырыс қорытындысы</h3>
                    <dl>
                        <dt>Клиент</dt><dd><asp:Literal ID="litSumName" runat="server" Text="—" /></dd>
                        <dt>Тауар санаты</dt><dd><asp:Literal ID="litSumCategory" runat="server" Text="—" /></dd>
                        <dt>Саны</dt><dd><asp:Literal ID="litSumQty" runat="server" Text="—" /></dd>
                        <dt>Жеткізу тәсілі</dt><dd><asp:Literal ID="litSumDelivery" runat="server" Text="—" /></dd>
                        <dt>Тапсырыс күні</dt><dd><asp:Literal ID="litSumDate" runat="server" Text="—" /></dd>
                        <dt>Қосымша қызметтер</dt><dd><asp:Literal ID="litSumExtras" runat="server" Text="—" /></dd>
                        <dt>Жалпы құны</dt><dd style="font-size:1.6rem;color:#c4a35a;"><asp:Literal ID="litSumTotal" runat="server" Text="—" /></dd>
                    </dl>
                </div>
            </aside>
        </div>
    </section>
</asp:Content>
<asp:Content ID="Scripts" ContentPlaceHolderID="ScriptContent" runat="server">
    <script>
        function validateOrderDate(sender, args) {
            var value = args.Value;
            if (!value) { args.IsValid = false; return; }
            var d = new Date(value + "T00:00:00");
            var today = new Date(); today.setHours(0, 0, 0, 0);
            var max = new Date(today); max.setDate(max.getDate() + 30);
            args.IsValid = d >= today && d <= max;
        }
    </script>
</asp:Content>
