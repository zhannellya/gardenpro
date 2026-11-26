<%@ Page Title="Тауарлар" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Products.aspx.cs" Inherits="GardenPro.Products" %>
<asp:Content ID="Head" ContentPlaceHolderID="HeadContent" runat="server" />
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-hero">
        <div class="container">
            <div class="kicker">Каталог</div>
            <h1>Барлық тауарлар</h1>
            <p>Гүлдер, көшеттер, құралдар және тыңайтқыштар. Сүзгі, іздеу және бағаны есептеу.</p>
        </div>
    </div>

    <section class="section">
        <div class="container catalog-layout">
            <div>
                <div class="panel filters">
                    <div>
                        <asp:Label runat="server" AssociatedControlID="ddlCategory" Text="Санат" />
                        <asp:DropDownList ID="ddlCategory" runat="server">
                            <asp:ListItem Value="" Text="Барлық санаттар" />
                            <asp:ListItem Value="Гүлдер" Text="Гүлдер" />
                            <asp:ListItem Value="Көшеттер" Text="Көшеттер" />
                            <asp:ListItem Value="Бақша құралдары" Text="Бақша құралдары" />
                            <asp:ListItem Value="Топырақ және тыңайтқыштар" Text="Топырақ және тыңайтқыштар" />
                        </asp:DropDownList>
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtSearchCatalog" Text="Іздеу" />
                        <asp:TextBox ID="txtSearchCatalog" runat="server" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtMinPrice" Text="Мин. баға" />
                        <asp:TextBox ID="txtMinPrice" runat="server" TextMode="Number" Text="0" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="txtMaxPrice" Text="Макс. баға" />
                        <asp:TextBox ID="txtMaxPrice" runat="server" TextMode="Number" Text="100000" />
                    </div>
                    <div>
                        <asp:Label runat="server" AssociatedControlID="ddlSort" Text="Сұрыптау" />
                        <asp:DropDownList ID="ddlSort" runat="server" AutoPostBack="true" OnSelectedIndexChanged="btnFilter_Click">
                            <asp:ListItem Value="name" Text="Атауы" />
                            <asp:ListItem Value="price_asc" Text="Бағасы: арзан" />
                            <asp:ListItem Value="price_desc" Text="Бағасы: қымбат" />
                        </asp:DropDownList>
                    </div>
                    <div>
                        <asp:Button ID="btnFilter" runat="server" Text="Сүзгілеу" CssClass="btn btn-primary" OnClick="btnFilter_Click" CausesValidation="false" />
                    </div>
                </div>

                <asp:Repeater ID="rptProducts" runat="server" OnItemCommand="rptProducts_ItemCommand">
                    <HeaderTemplate><div class="grid-3"></HeaderTemplate>
                    <ItemTemplate>
                        <article class="product-card">
                            <div class="thumb"><img src='<%# ResolveUrl(Eval("ImageUrl").ToString()) %>' alt='<%# Eval("Name") %>' /></div>
                            <div class="product-body">
                                <span class="badge"><%# Eval("Category") %></span>
                                <h3><%# Eval("Name") %></h3>
                                <div class="price"><%# string.Format("{0:N0} ₸", Eval("Price")) %></div>
                                <div class="stock">Қор: <%# Eval("Stock") %> дана</div>
                                <p><%# Eval("Description") %></p>
                                <div class="card-actions">
                                    <a class="btn btn-outline btn-small" href='<%# ResolveUrl("~/ProductDetails.aspx?id=" + Eval("ProductId")) %>'>Толығырақ</a>
                                    <asp:LinkButton runat="server" CssClass="btn btn-primary btn-small" CommandName="AddToCart" CommandArgument='<%# Eval("ProductId") %>' Text="Себетке қосу" />
                                </div>
                            </div>
                        </article>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>
                <asp:Panel ID="pnlNoCards" runat="server" Visible="false" CssClass="details-empty">
                    Сүзгіге сай тауар табылмады.
                </asp:Panel>

                <%-- Міндетті талап: SqlDataSource + GridView (AutoGenerateColumns=False, сұрыптау, беттеу=5, Таңдау) және DetailsView. SELECT * қолданылмайды. --%>
                <h2 style="margin-top:40px;">Кесте түріндегі каталог</h2>
                <p>SqlDataSource, GridView және DetailsView арқылы дерекқорға қосылған тізім.</p>

                <asp:SqlDataSource ID="dsProducts" runat="server"
                    ConnectionString="<%$ ConnectionStrings:GardenProConnection %>"
                    SelectCommand="SELECT ProductId, Name, Category, Price, Stock, Description, ImageUrl, Status FROM Products WHERE Status = N'Белсенді' AND (@Category = '' OR Category = @Category) AND (@Search = '' OR Name LIKE '%' + @Search + '%' OR Description LIKE '%' + @Search + '%') AND Price &gt;= @MinPrice AND Price &lt;= @MaxPrice">
                    <SelectParameters>
                        <asp:ControlParameter Name="Category" ControlID="ddlCategory" PropertyName="SelectedValue" Type="String" DefaultValue="" />
                        <asp:ControlParameter Name="Search" ControlID="txtSearchCatalog" PropertyName="Text" Type="String" DefaultValue="" />
                        <asp:ControlParameter Name="MinPrice" ControlID="txtMinPrice" PropertyName="Text" Type="Decimal" DefaultValue="0" />
                        <asp:ControlParameter Name="MaxPrice" ControlID="txtMaxPrice" PropertyName="Text" Type="Decimal" DefaultValue="100000" />
                    </SelectParameters>
                </asp:SqlDataSource>

                <div class="table-wrap panel">
                    <asp:GridView ID="gvProducts" runat="server"
                        DataSourceID="dsProducts"
                        DataKeyNames="ProductId"
                        AutoGenerateColumns="False"
                        AllowPaging="True"
                        AllowSorting="True"
                        PageSize="5"
                        CssClass="asp-grid"
                        SelectedRowStyle-CssClass="gv-selected"
                        PagerStyle-CssClass="pager"
                        EmptyDataText="Сүзгіге сай тауар табылмады."
                        OnSelectedIndexChanged="gvProducts_SelectedIndexChanged">
                        <Columns>
                            <asp:CommandField ShowSelectButton="True" SelectText="Таңдау" />
                            <asp:BoundField DataField="ProductId" HeaderText="№" SortExpression="ProductId" />
                            <asp:BoundField DataField="Name" HeaderText="Атауы" SortExpression="Name" />
                            <asp:BoundField DataField="Category" HeaderText="Санаты" SortExpression="Category" />
                            <asp:BoundField DataField="Price" HeaderText="Бағасы (₸)" SortExpression="Price" DataFormatString="{0:N0}" />
                            <asp:BoundField DataField="Stock" HeaderText="Қоры" SortExpression="Stock" />
                        </Columns>
                    </asp:GridView>
                </div>

                <h3>Тауардың толық мәліметі</h3>
                <asp:SqlDataSource ID="dsProductDetails" runat="server"
                    ConnectionString="<%$ ConnectionStrings:GardenProConnection %>"
                    SelectCommand="SELECT ProductId, Name, Category, Price, Stock, Description, ImageUrl, Status FROM Products WHERE ProductId = @ProductId">
                    <SelectParameters>
                        <asp:ControlParameter Name="ProductId" ControlID="gvProducts" PropertyName="SelectedValue" Type="Int32" DefaultValue="0" />
                    </SelectParameters>
                </asp:SqlDataSource>

                <asp:DetailsView ID="dvProduct" runat="server"
                    DataSourceID="dsProductDetails"
                    AutoGenerateRows="False"
                    CssClass="asp-grid"
                    EmptyDataText="Толық мәліметті көру үшін тауарды таңдаңыз.">
                    <Fields>
                        <asp:BoundField DataField="ProductId" HeaderText="Тауар ID" />
                        <asp:BoundField DataField="Name" HeaderText="Тауар атауы" />
                        <asp:BoundField DataField="Category" HeaderText="Санаты" />
                        <asp:BoundField DataField="Price" HeaderText="Бағасы" DataFormatString="{0:N0} ₸" />
                        <asp:BoundField DataField="Stock" HeaderText="Қоры" />
                        <asp:BoundField DataField="Description" HeaderText="Сипаттамасы" />
                    </Fields>
                </asp:DetailsView>
            </div>

            <aside class="panel calc-card" style="padding:0;">
                <img src="<%= ResolveUrl("~/Images/products/rose-seedling.jpg") %>" alt="Раушан көшеті" />
                <div class="calc-body">
                    <div class="kicker">AJAX есептеуіш</div>
                    <h3>Раушан көшеті</h3>
                    <p>Бір дана бағасы: <strong>7 500 ₸</strong></p>
                    <asp:UpdatePanel ID="upCalc" runat="server" UpdateMode="Conditional">
                        <ContentTemplate>
                            <asp:Label runat="server" AssociatedControlID="txtCalcQty" Text="Саны" />
                            <asp:TextBox ID="txtCalcQty" runat="server" ClientIDMode="Static" />
                            <asp:Label ID="lblCalcError" runat="server" CssClass="field-error" ClientIDMode="Static" />
                            <asp:Button ID="btnCalc" runat="server" Text="Есептеу" CssClass="btn btn-primary btn-block" style="margin-top:12px;"
                                OnClick="btnCalc_Click"
                                OnClientClick="return GardenPro.validateCalcQty('txtCalcQty','lblCalcError');" />
                            <asp:UpdateProgress ID="prgCalc" runat="server" AssociatedUpdatePanelID="upCalc">
                                <ProgressTemplate>
                                    <div class="progress-label">Есептелуде…</div>
                                </ProgressTemplate>
                            </asp:UpdateProgress>
                            <div style="margin-top:14px;">Жалпы құны</div>
                            <div class="total-lg"><asp:Literal ID="litCalcTotal" runat="server" Text="—" /></div>
                        </ContentTemplate>
                    </asp:UpdatePanel>
                </div>
            </aside>
        </div>
    </section>
</asp:Content>
