using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.SessionState;
using GardenPro.Models;

namespace GardenPro.Helpers
{
    public static class CartHelper
    {
        private const string CartKey = "GardenProCart";

        public static List<CartItem> GetCart(HttpSessionState session)
        {
            List<CartItem> cart = session[CartKey] as List<CartItem>;
            if (cart == null)
            {
                cart = new List<CartItem>();
                session[CartKey] = cart;
            }
            return cart;
        }

        public static void Add(HttpSessionState session, CartItem item)
        {
            List<CartItem> cart = GetCart(session);
            CartItem existing = cart.FirstOrDefault(x => x.ProductId == item.ProductId);
            if (existing != null)
            {
                existing.Quantity += item.Quantity;
            }
            else
            {
                cart.Add(item);
            }
        }

        public static void Remove(HttpSessionState session, int productId)
        {
            GetCart(session).RemoveAll(x => x.ProductId == productId);
        }

        public static void Clear(HttpSessionState session)
        {
            session[CartKey] = new List<CartItem>();
        }

        public static int Count(HttpSessionState session)
        {
            return GetCart(session).Sum(x => x.Quantity);
        }

        public static decimal Total(HttpSessionState session)
        {
            return GetCart(session).Sum(x => x.LineTotal);
        }
    }
}
