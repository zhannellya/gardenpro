using System;
using System.Data;
using System.Web;
using System.Web.SessionState;
using System.Web.UI;

namespace GardenPro.Helpers
{
    public static class AuthHelper
    {
        public const string RoleAdmin = "Admin";
        public const string RoleOperator = "Operator";

        public static bool TryLogin(string login, string password, HttpSessionState session)
        {
            if (string.IsNullOrWhiteSpace(login) || string.IsNullOrWhiteSpace(password))
            {
                return false;
            }

            DataTable table = Database.Table(
                @"SELECT OperatorId, FullName, Login, PasswordHash, ServiceId, Role, WindowId, IsActive
                  FROM Operators
                  WHERE Login = @Login AND IsActive = 1",
                Database.Param("@Login", login.Trim()));

            if (table.Rows.Count == 0)
            {
                return false;
            }

            DataRow row = table.Rows[0];
            if (!PasswordHasher.VerifyPassword(password, Convert.ToString(row["PasswordHash"])))
            {
                return false;
            }

            session["UserId"] = Convert.ToInt32(row["OperatorId"]);
            session["FullName"] = Convert.ToString(row["FullName"]);
            session["Login"] = Convert.ToString(row["Login"]);
            session["Role"] = Convert.ToString(row["Role"]);
            session["ServiceId"] = row["ServiceId"] == DBNull.Value ? (int?)null : Convert.ToInt32(row["ServiceId"]);
            session["WindowId"] = row["WindowId"] == DBNull.Value ? (int?)null : Convert.ToInt32(row["WindowId"]);
            return true;
        }

        public static void Logout(HttpSessionState session)
        {
            session.Clear();
            session.Abandon();
        }

        public static bool IsAuthenticated(HttpSessionState session)
        {
            return session != null && session["UserId"] != null;
        }

        public static bool IsAdmin(HttpSessionState session)
        {
            return IsAuthenticated(session) && string.Equals(Convert.ToString(session["Role"]), RoleAdmin, StringComparison.OrdinalIgnoreCase);
        }

        public static bool IsOperator(HttpSessionState session)
        {
            return IsAuthenticated(session) && string.Equals(Convert.ToString(session["Role"]), RoleOperator, StringComparison.OrdinalIgnoreCase);
        }

        public static void RequireAdmin(Page page)
        {
            if (!IsAdmin(page.Session))
            {
                page.Response.Redirect("~/Login.aspx?returnUrl=" + HttpUtility.UrlEncode(page.Request.RawUrl), true);
            }
        }

        public static void RequireOperator(Page page)
        {
            if (!IsOperator(page.Session) && !IsAdmin(page.Session))
            {
                page.Response.Redirect("~/Login.aspx?returnUrl=" + HttpUtility.UrlEncode(page.Request.RawUrl), true);
            }
        }
    }
}
