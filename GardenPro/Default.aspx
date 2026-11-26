<%@ Page Title="Басты бет" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="GardenPro.Default" %>
<asp:Content ID="Head" ContentPlaceHolderID="HeadContent" runat="server">
    <meta name="description" content="GardenPro — гүлдер, көшеттер және бақша тауарлары" />
</asp:Content>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <section class="hero" style="background-image:url('<%= ResolveUrl("~/Images/hero-garden.jpg") %>');">
        <div class="container hero-content">
            <div class="eyebrow">GardenPro · Қазақстан</div>
            <h1>Бақшаңызға қажеттінің бәрі — бір жерде!</h1>
            <p>
                GardenPro — гүлдер, көшеттер, бақша құралдары, топырақ пен тыңайтқыштарды
                сататын заманауи интернет-дүкен. Біз сапалы өнімді қолжетімді бағамен
                жеткізіп, кеңес пен электронды кезек қызметін ұсынамыз.
            </p>
            <div class="hero-actions">
                <a class="btn btn-primary" href="<%= ResolveUrl("~/Products.aspx") %>">Тауарларды қарау</a>
                <a class="btn btn-ghost" href="<%= ResolveUrl("~/Order.aspx") %>">Тапсырыс беру</a>
            </div>
        </div>
    </section>

    <section class="section">
        <div class="container">
            <div class="section-head">
                <div>
                    <div class="kicker">Санаттар</div>
                    <h2>Танымал санаттар</h2>
                </div>
            </div>
            <div class="grid-4">
                <a class="category-card" href="<%= ResolveUrl("~/Products.aspx?category=Гүлдер") %>">
                    <img src="<%= ResolveUrl("~/Images/cat-flowers.jpg") %>" alt="Гүлдер" />
                    <span>Гүлдер</span>
                </a>
                <a class="category-card" href="<%= ResolveUrl("~/Products.aspx?category=Көшеттер") %>">
                    <img src="<%= ResolveUrl("~/Images/cat-seedlings.jpg") %>" alt="Көшеттер" />
                    <span>Көшеттер</span>
                </a>
                <a class="category-card" href="<%= ResolveUrl("~/Products.aspx?category=Бақша құралдары") %>">
                    <img src="<%= ResolveUrl("~/Images/cat-tools.jpg") %>" alt="Бақша құралдары" />
                    <span>Бақша құралдары</span>
                </a>
                <a class="category-card" href="<%= ResolveUrl("~/Products.aspx?category=Топырақ және тыңайтқыштар") %>">
                    <img src="<%= ResolveUrl("~/Images/cat-soil.jpg") %>" alt="Топырақ және тыңайтқыштар" />
                    <span>Топырақ және тыңайтқыштар</span>
                </a>
            </div>
        </div>
    </section>

    <section class="section" style="padding-top:0;">
        <div class="container">
            <div class="section-head">
                <div>
                    <div class="kicker">Үздік таңдау</div>
                    <h2>Танымал тауарлар</h2>
                </div>
                <a class="btn btn-outline" href="<%= ResolveUrl("~/Products.aspx") %>">Барлығын көру</a>
            </div>
            <asp:Repeater ID="rptPopular" runat="server" OnItemCommand="rptPopular_ItemCommand">
                <HeaderTemplate><div class="grid-4"></HeaderTemplate>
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
                                <a class="btn btn-outline btn-small" href='<%# ResolveUrl("~/ProductDetails.aspx?id=" + Eval("ProductId")) %>">Толығырақ</a>
                                <asp:LinkButton runat="server" CssClass="btn btn-primary btn-small" CommandName="AddToCart" CommandArgument='<%# Eval("ProductId") %>' Text="Себетке қосу" />
                            </div>
                        </div>
                    </article>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
            <asp:Literal ID="litPopularError" runat="server" />
        </div>
    </section>

    <section class="section" style="padding-top:0;">
        <div class="container">
            <div class="section-head">
                <div>
                    <div class="kicker">Арнайы ұсыныс</div>
                    <h2>Арнайы ұсыныстар</h2>
                </div>
            </div>
            <div class="grid-3">
                <article class="offer-card">
                    <img src="<%= ResolveUrl("~/Images/products/rose.jpg") %>" alt="Раушан" />
                    <div class="overlay">
                        <span class="badge">−15%</span>
                        <h3>Раушан гүлдері жиынтығы</h3>
                        <p>Сыйлыққа арналған хош иісті раушандар.</p>
                    </div>
                </article>
                <article class="offer-card">
                    <img src="<%= ResolveUrl("~/Images/products/apple-tree.jpg") %>" alt="Көшет" />
                    <div class="overlay">
                        <span class="badge">Көктем</span>
                        <h3>Жеміс ағашы көшеттері</h3>
                        <p>Алма, құлпынай және раушан көшеттері.</p>
                    </div>
                </article>
                <article class="offer-card">
                    <img src="<%= ResolveUrl("~/Images/products/drip-irrigation.jpg") %>" alt="Суару" />
                    <div class="overlay">
                        <span class="badge">Жинақ</span>
                        <h3>Тамшылатып суару</h3>
                        <p>Суды үнемдеп, бақшаны автоматты суарыңыз.</p>
                    </div>
                </article>
            </div>
        </div>
    </section>

    <section class="section" style="padding-top:0;">
        <div class="container">
            <div class="section-head">
                <div>
                    <div class="kicker">Неге біз</div>
                    <h2>Артықшылықтарымыз</h2>
                </div>
            </div>
            <div class="grid-4">
                <div class="info-card"><div class="info-icon">🌿</div><h3>Сапалы өнім</h3><p>Көшеттер мен құралдар тек тексерілген жеткізушілерден.</p></div>
                <div class="info-card"><div class="info-icon">₸</div><h3>Қолжетімді баға</h3><p>Ашық баға, жасырын төлемсіз, теңгемен есептеу.</p></div>
                <div class="info-card"><div class="info-icon">🚚</div><h3>Жылдам жеткізу</h3><p>Қала ішінде курьер, ел бойынша пошта және өзін-өзі алу.</p></div>
                <div class="info-card"><div class="info-icon">🤝</div><h3>Сенімді қызмет</h3><p>Кеңес, электронды кезек және қайтару қызметі.</p></div>
            </div>
        </div>
    </section>

    <section class="section" style="padding-top:0;">
        <div class="container">
            <div class="section-head">
                <div>
                    <div class="kicker">Пікірлер</div>
                    <h2>Клиенттердің пікірі</h2>
                </div>
            </div>
            <asp:Repeater ID="rptReviews" runat="server">
                <HeaderTemplate><div class="grid-4"></HeaderTemplate>
                <ItemTemplate>
                    <article class="review-card">
                        <div class="stars"><%# Stars((int)Eval("Rating")) %></div>
                        <p><%# Eval("Comment") %></p>
                        <div class="review-meta"><%# Eval("AuthorName") %> · <%# Eval("City") %></div>
                    </article>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
        </div>
    </section>
</asp:Content>
