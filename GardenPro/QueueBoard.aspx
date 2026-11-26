<%@ Page Title="Кезек таблосы" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="QueueBoard.aspx.cs" Inherits="GardenPro.QueueBoard" %>
<asp:Content ID="Main" ContentPlaceHolderID="MainContent" runat="server">
    <div class="board-page">
        <div class="container board-wrap">
            <asp:Timer ID="tmrBoard" runat="server" Interval="3000" OnTick="tmrBoard_Tick" />
            <asp:UpdatePanel ID="upBoard" runat="server" UpdateMode="Conditional">
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="tmrBoard" EventName="Tick" />
                </Triggers>
                <ContentTemplate>
                    <div class="board-clock">
                        <asp:Literal ID="litDateTime" runat="server" />
                    </div>
                    <div class="now-serving">
                        <div class="label">Қазір шақырылуда</div>
                        <div class="ticket-xl"><asp:Literal ID="litNowTicket" runat="server" Text="—" /></div>
                        <div class="window-xl">Терезе <asp:Literal ID="litNowWindow" runat="server" Text="—" /></div>
                        <div class="waiting-count">Күтіп тұрған клиенттер: <strong><asp:Literal ID="litWaiting" runat="server" Text="0" /></strong></div>
                    </div>
                    <h2 style="color:#dcedc8;">Келесі клиенттер</h2>
                    <asp:Repeater ID="rptNext" runat="server">
                        <HeaderTemplate><div class="next-list"></HeaderTemplate>
                        <ItemTemplate>
                            <div class="next-item">
                                <strong><%# Eval("TicketNumber") %></strong>
                                <%# Eval("FullName") %><br />
                                <%# Eval("ServiceName") %>
                            </div>
                        </ItemTemplate>
                        <FooterTemplate></div></FooterTemplate>
                    </asp:Repeater>
                    <asp:Panel ID="pnlNoNext" runat="server" Visible="false" CssClass="details-empty" style="background:#10261b;color:#a5d6a7;">
                        Қазір күтіп тұрған келесі клиент жоқ.
                    </asp:Panel>
                </ContentTemplate>
            </asp:UpdatePanel>
        </div>
    </div>
</asp:Content>
