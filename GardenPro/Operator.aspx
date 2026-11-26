<%@ Page Title="Оператор панелі" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Operator.aspx.cs" Inherits="GardenPro.Operator" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <div class="kicker">Оператор</div>
            <h1>Оператор панелі</h1>
            <p>
                <asp:Literal ID="litOperator" runat="server" /> ·
                Қызмет: <asp:Literal ID="litService" runat="server" /> ·
                Терезе:
                <asp:DropDownList ID="ddlWindow" runat="server" AutoPostBack="true" OnSelectedIndexChanged="ddlWindow_SelectedIndexChanged" />
            </p>
        </div>
    </div>
    <section class="section">
        <div class="container">
            <div class="card-actions" style="margin-bottom:16px;">
                <asp:Button ID="btnCallNext" runat="server" Text="Келесіні шақыру" CssClass="btn btn-primary" OnClick="btnCallNext_Click" CausesValidation="false" />
                <asp:Button ID="btnRefresh" runat="server" Text="Жаңарту" CssClass="btn btn-outline" OnClick="btnRefresh_Click" CausesValidation="false" />
            </div>
            <asp:Label ID="lblMessage" runat="server" />
            <div class="table-wrap panel">
                <asp:GridView ID="gvQueue" runat="server"
                    AutoGenerateColumns="False"
                    DataKeyNames="TicketId"
                    CssClass="asp-grid"
                    EmptyDataText="Бүгінгі күні осы қызмет бойынша кезек жоқ."
                    OnRowCommand="gvQueue_RowCommand">
                    <Columns>
                        <asp:BoundField DataField="TicketNumber" HeaderText="Нөмір" />
                        <asp:BoundField DataField="FullName" HeaderText="Клиент" />
                        <asp:BoundField DataField="ServiceName" HeaderText="Қызмет" />
                        <asp:BoundField DataField="CreatedAt" HeaderText="Тіркелген уақыты" DataFormatString="{0:HH:mm}" />
                        <asp:BoundField DataField="Status" HeaderText="Мәртебесі" />
                        <asp:BoundField DataField="ProductInfo" HeaderText="Ақпарат" />
                        <asp:TemplateField HeaderText="Әрекет">
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CommandName="Start" CommandArgument='<%# Eval("TicketId") %>' Text="Бастау" CssClass="btn btn-small btn-outline" />
                                <asp:LinkButton runat="server" CommandName="Complete" CommandArgument='<%# Eval("TicketId") %>' Text="Аяқтау" CssClass="btn btn-small btn-primary" />
                                <asp:LinkButton runat="server" CommandName="Absent" CommandArgument='<%# Eval("TicketId") %>' Text="Келмеді" CssClass="btn btn-small btn-outline" />
                                <asp:LinkButton runat="server" CommandName="Cancel" CommandArgument='<%# Eval("TicketId") %>' Text="Болдырмау" CssClass="btn btn-small btn-danger"
                                    OnClientClick="return confirm('Кезекті болдырмауға сенімдісіз бе?');" />
                            </ItemTemplate>
                        </asp:TemplateField>
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </section>
</asp:Content>
