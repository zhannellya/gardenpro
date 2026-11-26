<%@ Page Title="Әкімші панелі" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Admin.aspx.cs" Inherits="GardenPro.Admin" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <div class="kicker">Әкімші</div>
            <h1>Әкімші панелі</h1>
            <p>Тапсырыстар, тауарлар, кезек, қызметтер, операторлар және терезелер.</p>
        </div>
    </div>
    <section class="section">
        <div class="container admin-layout">
            <aside class="panel side-nav">
                <asp:LinkButton ID="lnkDash" runat="server" Text="Статистика" OnClick="Menu_Click" CommandArgument="0" />
                <asp:LinkButton ID="lnkProducts" runat="server" Text="Тауарлар" OnClick="Menu_Click" CommandArgument="1" />
                <asp:LinkButton ID="lnkCategories" runat="server" Text="Санаттар" OnClick="Menu_Click" CommandArgument="2" />
                <asp:LinkButton ID="lnkServices" runat="server" Text="Қызметтер" OnClick="Menu_Click" CommandArgument="3" />
                <asp:LinkButton ID="lnkOperators" runat="server" Text="Операторлар" OnClick="Menu_Click" CommandArgument="4" />
                <asp:LinkButton ID="lnkWindows" runat="server" Text="Терезелер" OnClick="Menu_Click" CommandArgument="5" />
                <asp:LinkButton ID="lnkOrders" runat="server" Text="Тапсырыстар" OnClick="Menu_Click" CommandArgument="6" />
                <asp:LinkButton ID="lnkQueue" runat="server" Text="Кезек" OnClick="Menu_Click" CommandArgument="7" />
            </aside>
            <div>
                <asp:Label ID="lblAdminMsg" runat="server" />
                <asp:MultiView ID="mvAdmin" runat="server" ActiveViewIndex="0">
                    <asp:View ID="viewDash" runat="server">
                        <div class="dash-grid">
                            <div class="stat-card">Тапсырыстар<b><asp:Literal ID="litTotalOrders" runat="server" /></b></div>
                            <div class="stat-card">Тауарлар<b><asp:Literal ID="litTotalProducts" runat="server" /></b></div>
                            <div class="stat-card">Күтіп тұрғандар<b><asp:Literal ID="litWaiting" runat="server" /></b></div>
                            <div class="stat-card">Аяқталған тапсырыстар<b><asp:Literal ID="litCompletedOrders" runat="server" /></b></div>
                        </div>
                        <h3>Бүгінгі статистика</h3>
                        <div class="dash-grid">
                            <div class="stat-card">Бүгінгі тапсырыс<b><asp:Literal ID="litTodayOrders" runat="server" /></b></div>
                            <div class="stat-card">Бүгінгі кіріс<b><asp:Literal ID="litTodayRevenue" runat="server" /></b></div>
                            <div class="stat-card">Бүгінгі кезек<b><asp:Literal ID="litTodayQueue" runat="server" /></b></div>
                            <div class="stat-card">Аяқталған кезек<b><asp:Literal ID="litTodayDone" runat="server" /></b></div>
                        </div>
                    </asp:View>

                    <asp:View ID="viewProducts" runat="server">
                        <h2>Тауарларды басқару</h2>
                        <div class="form-grid panel">
                            <div>
                                <asp:Label runat="server" Text="Атауы" AssociatedControlID="txtPName" />
                                <asp:TextBox ID="txtPName" runat="server" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Санат" AssociatedControlID="ddlPCategory" />
                                <asp:DropDownList ID="ddlPCategory" runat="server" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Бағасы" AssociatedControlID="txtPPrice" />
                                <asp:TextBox ID="txtPPrice" runat="server" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Қор" AssociatedControlID="txtPStock" />
                                <asp:TextBox ID="txtPStock" runat="server" />
                            </div>
                            <div class="full">
                                <asp:Label runat="server" Text="Сипаттамасы" AssociatedControlID="txtPDesc" />
                                <asp:TextBox ID="txtPDesc" runat="server" TextMode="MultiLine" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Сурет жолы" AssociatedControlID="txtPImage" />
                                <asp:TextBox ID="txtPImage" runat="server" Text="~/Images/products/tulip.jpg" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Мәртебесі" AssociatedControlID="ddlPStatus" />
                                <asp:DropDownList ID="ddlPStatus" runat="server">
                                    <asp:ListItem Text="Белсенді" />
                                    <asp:ListItem Text="Жасырын" />
                                </asp:DropDownList>
                            </div>
                            <div class="full">
                                <asp:HiddenField ID="hfProductId" runat="server" />
                                <asp:Button ID="btnSaveProduct" runat="server" Text="Тауарды сақтау" CssClass="btn btn-primary" OnClick="btnSaveProduct_Click" />
                                <asp:Button ID="btnCancelProduct" runat="server" Text="Болдырмау" CssClass="btn btn-outline" OnClick="btnCancelProduct_Click" />
                            </div>
                        </div>
                        <div class="table-wrap panel">
                            <asp:GridView ID="gvAdminProducts" runat="server" AutoGenerateColumns="False" DataKeyNames="ProductId" CssClass="asp-grid"
                                OnRowCommand="gvAdminProducts_RowCommand" EmptyDataText="Тауар жоқ.">
                                <Columns>
                                    <asp:BoundField DataField="ProductId" HeaderText="ID" />
                                    <asp:BoundField DataField="Name" HeaderText="Атауы" />
                                    <asp:BoundField DataField="Category" HeaderText="Санаты" />
                                    <asp:BoundField DataField="Price" HeaderText="Бағасы" DataFormatString="{0:N0}" />
                                    <asp:BoundField DataField="Stock" HeaderText="Қоры" />
                                    <asp:BoundField DataField="Status" HeaderText="Мәртебесі" />
                                    <asp:TemplateField>
                                        <ItemTemplate>
                                            <asp:LinkButton runat="server" CommandName="EditItem" CommandArgument='<%# Eval("ProductId") %>' Text="Өңдеу" />
                                            |
                                            <asp:LinkButton runat="server" CommandName="DeleteItem" CommandArgument='<%# Eval("ProductId") %>' Text="Жою"
                                                OnClientClick="return confirm('Тауарды жоюға сенімдісіз бе?');" />
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>
                    </asp:View>

                    <asp:View ID="viewCategories" runat="server">
                        <h2>Санаттар</h2>
                        <div class="form-grid panel">
                            <div>
                                <asp:Label runat="server" Text="Атауы" AssociatedControlID="txtCatName" />
                                <asp:TextBox ID="txtCatName" runat="server" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Сипаттамасы" AssociatedControlID="txtCatDesc" />
                                <asp:TextBox ID="txtCatDesc" runat="server" />
                            </div>
                            <div class="full">
                                <asp:Button ID="btnAddCategory" runat="server" Text="Санат қосу" CssClass="btn btn-primary" OnClick="btnAddCategory_Click" />
                            </div>
                        </div>
                        <asp:GridView ID="gvCategories" runat="server" AutoGenerateColumns="False" DataKeyNames="CategoryId" CssClass="asp-grid"
                            OnRowDeleting="gvCategories_RowDeleting" EmptyDataText="Санат жоқ.">
                            <Columns>
                                <asp:BoundField DataField="CategoryId" HeaderText="ID" />
                                <asp:BoundField DataField="Name" HeaderText="Атауы" />
                                <asp:BoundField DataField="Description" HeaderText="Сипаттамасы" />
                                <asp:CommandField ShowDeleteButton="True" DeleteText="Жою" />
                            </Columns>
                        </asp:GridView>
                    </asp:View>

                    <asp:View ID="viewServices" runat="server">
                        <h2>Қызметтер</h2>
                        <div class="form-grid panel">
                            <div>
                                <asp:Label runat="server" Text="Код" AssociatedControlID="txtSvcCode" />
                                <asp:TextBox ID="txtSvcCode" runat="server" MaxLength="5" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Атауы" AssociatedControlID="txtSvcName" />
                                <asp:TextBox ID="txtSvcName" runat="server" />
                            </div>
                            <div class="full">
                                <asp:Button ID="btnAddService" runat="server" Text="Қызмет қосу" CssClass="btn btn-primary" OnClick="btnAddService_Click" />
                            </div>
                        </div>
                        <asp:GridView ID="gvServices" runat="server" AutoGenerateColumns="False" DataKeyNames="ServiceId" CssClass="asp-grid"
                            OnRowCommand="gvServices_RowCommand" EmptyDataText="Қызмет жоқ.">
                            <Columns>
                                <asp:BoundField DataField="ServiceId" HeaderText="ID" />
                                <asp:BoundField DataField="ServiceCode" HeaderText="Код" />
                                <asp:BoundField DataField="ServiceName" HeaderText="Атауы" />
                                <asp:BoundField DataField="IsActive" HeaderText="Белсенді" />
                                <asp:TemplateField>
                                    <ItemTemplate>
                                        <asp:LinkButton runat="server" CommandName="Toggle" CommandArgument='<%# Eval("ServiceId") %>' Text="Күйін ауыстыру" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </asp:View>

                    <asp:View ID="viewOperators" runat="server">
                        <h2>Операторлар</h2>
                        <div class="form-grid panel">
                            <div>
                                <asp:Label runat="server" Text="Аты-жөні" AssociatedControlID="txtOpName" />
                                <asp:TextBox ID="txtOpName" runat="server" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Логин" AssociatedControlID="txtOpLogin" />
                                <asp:TextBox ID="txtOpLogin" runat="server" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Құпиясөз" AssociatedControlID="txtOpPassword" />
                                <asp:TextBox ID="txtOpPassword" runat="server" TextMode="Password" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Рөл" AssociatedControlID="ddlOpRole" />
                                <asp:DropDownList ID="ddlOpRole" runat="server">
                                    <asp:ListItem Text="Operator" />
                                    <asp:ListItem Text="Admin" />
                                </asp:DropDownList>
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Қызмет" AssociatedControlID="ddlOpService" />
                                <asp:DropDownList ID="ddlOpService" runat="server" />
                            </div>
                            <div class="full">
                                <asp:Button ID="btnAddOperator" runat="server" Text="Оператор қосу" CssClass="btn btn-primary" OnClick="btnAddOperator_Click" />
                            </div>
                        </div>
                        <asp:GridView ID="gvOperators" runat="server" AutoGenerateColumns="False" DataKeyNames="OperatorId" CssClass="asp-grid"
                            OnRowDeleting="gvOperators_RowDeleting" EmptyDataText="Оператор жоқ.">
                            <Columns>
                                <asp:BoundField DataField="OperatorId" HeaderText="ID" />
                                <asp:BoundField DataField="FullName" HeaderText="Аты-жөні" />
                                <asp:BoundField DataField="Login" HeaderText="Логин" />
                                <asp:BoundField DataField="Role" HeaderText="Рөл" />
                                <asp:BoundField DataField="ServiceName" HeaderText="Қызмет" />
                                <asp:CommandField ShowDeleteButton="True" DeleteText="Жою" />
                            </Columns>
                        </asp:GridView>
                    </asp:View>

                    <asp:View ID="viewWindows" runat="server">
                        <h2>Қызмет терезелері</h2>
                        <div class="form-grid panel">
                            <div>
                                <asp:Label runat="server" Text="Терезе нөмірі" AssociatedControlID="txtWinNumber" />
                                <asp:TextBox ID="txtWinNumber" runat="server" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Қызмет" AssociatedControlID="ddlWinService" />
                                <asp:DropDownList ID="ddlWinService" runat="server" />
                            </div>
                            <div class="full">
                                <asp:Button ID="btnAddWindow" runat="server" Text="Терезе қосу" CssClass="btn btn-primary" OnClick="btnAddWindow_Click" />
                            </div>
                        </div>
                        <asp:GridView ID="gvWindows" runat="server" AutoGenerateColumns="False" DataKeyNames="WindowId" CssClass="asp-grid"
                            OnRowCommand="gvWindows_RowCommand" EmptyDataText="Терезе жоқ.">
                            <Columns>
                                <asp:BoundField DataField="WindowId" HeaderText="ID" />
                                <asp:BoundField DataField="WindowNumber" HeaderText="Нөмір" />
                                <asp:BoundField DataField="ServiceName" HeaderText="Қызмет" />
                                <asp:BoundField DataField="IsActive" HeaderText="Белсенді" />
                                <asp:TemplateField>
                                    <ItemTemplate>
                                        <asp:LinkButton runat="server" CommandName="Toggle" CommandArgument='<%# Eval("WindowId") %>' Text="Күйін ауыстыру" />
                                    </ItemTemplate>
                                </asp:TemplateField>
                            </Columns>
                        </asp:GridView>
                    </asp:View>

                    <asp:View ID="viewOrders" runat="server">
                        <h2>Тапсырыстар</h2>
                        <div class="filters panel">
                            <div>
                                <asp:Label runat="server" Text="Басталу күні" AssociatedControlID="txtOrderFrom" />
                                <asp:TextBox ID="txtOrderFrom" runat="server" TextMode="Date" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Аяқталу күні" AssociatedControlID="txtOrderTo" />
                                <asp:TextBox ID="txtOrderTo" runat="server" TextMode="Date" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Мәртебесі" AssociatedControlID="ddlOrderStatus" />
                                <asp:DropDownList ID="ddlOrderStatus" runat="server">
                                    <asp:ListItem Value="" Text="Барлығы" />
                                    <asp:ListItem Text="Жаңа" />
                                    <asp:ListItem Text="Орындалуда" />
                                    <asp:ListItem Text="Аяқталды" />
                                    <asp:ListItem Text="Болдырылмады" />
                                </asp:DropDownList>
                            </div>
                            <div>
                                <asp:Button ID="btnFilterOrders" runat="server" Text="Сүзгілеу" CssClass="btn btn-primary" OnClick="btnFilterOrders_Click" />
                            </div>
                        </div>
                        <asp:GridView ID="gvOrders" runat="server" AutoGenerateColumns="False" CssClass="asp-grid"
                            EmptyDataText="Тапсырыс табылмады." AllowPaging="true" PageSize="8" OnPageIndexChanging="gvOrders_PageIndexChanging">
                            <Columns>
                                <asp:BoundField DataField="OrderId" HeaderText="ID" />
                                <asp:BoundField DataField="FullName" HeaderText="Клиент" />
                                <asp:BoundField DataField="ProductCategory" HeaderText="Санат" />
                                <asp:BoundField DataField="Quantity" HeaderText="Саны" />
                                <asp:BoundField DataField="DeliveryMethod" HeaderText="Жеткізу" />
                                <asp:BoundField DataField="OrderDate" HeaderText="Күні" DataFormatString="{0:dd.MM.yyyy}" />
                                <asp:BoundField DataField="TotalPrice" HeaderText="Құны" DataFormatString="{0:N0} ₸" />
                                <asp:BoundField DataField="Status" HeaderText="Мәртебесі" />
                            </Columns>
                        </asp:GridView>
                    </asp:View>

                    <asp:View ID="viewQueue" runat="server">
                        <h2>Кезек жазбалары</h2>
                        <div class="filters panel">
                            <div>
                                <asp:Label runat="server" Text="Күні" AssociatedControlID="txtQueueDate" />
                                <asp:TextBox ID="txtQueueDate" runat="server" TextMode="Date" />
                            </div>
                            <div>
                                <asp:Label runat="server" Text="Қызмет" AssociatedControlID="ddlQueueService" />
                                <asp:DropDownList ID="ddlQueueService" runat="server" />
                            </div>
                            <div>
                                <asp:Button ID="btnFilterQueue" runat="server" Text="Сүзгілеу" CssClass="btn btn-primary" OnClick="btnFilterQueue_Click" />
                            </div>
                        </div>
                        <asp:GridView ID="gvAdminQueue" runat="server" AutoGenerateColumns="False" CssClass="asp-grid"
                            EmptyDataText="Кезек жазбасы табылмады." AllowPaging="true" PageSize="8" OnPageIndexChanging="gvAdminQueue_PageIndexChanging">
                            <Columns>
                                <asp:BoundField DataField="TicketNumber" HeaderText="Нөмір" />
                                <asp:BoundField DataField="FullName" HeaderText="Клиент" />
                                <asp:BoundField DataField="ServiceName" HeaderText="Қызмет" />
                                <asp:BoundField DataField="CreatedAt" HeaderText="Уақыты" DataFormatString="{0:dd.MM.yyyy HH:mm}" />
                                <asp:BoundField DataField="Status" HeaderText="Мәртебесі" />
                                <asp:BoundField DataField="WindowNumber" HeaderText="Терезе" />
                            </Columns>
                        </asp:GridView>
                    </asp:View>
                </asp:MultiView>
            </div>
        </div>
    </section>
</asp:Content>
