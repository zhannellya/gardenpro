using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Text;
using System.Web;

namespace GardenPro.Helpers
{
    /// <summary>
    /// Visual Studio F5 кезінде базаны өзі құрады. SQL-ды қолмен орындау міндетті емес.
    /// </summary>
    public static class DatabaseSetup
    {
        private static readonly string[] Servers = new[]
        {
            @"(localdb)\MSSQLLocalDB",
            @".\SQLEXPRESS",
            @"localhost",
            @"."
        };

        private static string resolvedConnection;

        public static string ResolvedConnection
        {
            get { return resolvedConnection; }
        }

        public static void EnsureDatabase()
        {
            string sqlPath = HttpContext.Current != null
                ? HttpContext.Current.Server.MapPath("~/Database/GardenProDB.sql")
                : Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "Database", "GardenProDB.sql");

            foreach (string server in Servers)
            {
                try
                {
                    string master = "Data Source=" + server + ";Initial Catalog=master;Integrated Security=True;Connect Timeout=8";
                    using (SqlConnection connection = new SqlConnection(master))
                    {
                        connection.Open();
                        object dbId = new SqlCommand("SELECT DB_ID(N'GardenProDB')", connection).ExecuteScalar();
                        if (dbId == null || dbId == DBNull.Value)
                        {
                            new SqlCommand("CREATE DATABASE [GardenProDB]", connection).ExecuteNonQuery();
                        }
                    }

                    string garden = "Data Source=" + server + ";Initial Catalog=GardenProDB;Integrated Security=True;Connect Timeout=15";
                    using (SqlConnection connection = new SqlConnection(garden))
                    {
                        connection.Open();
                        object tableId = new SqlCommand("SELECT OBJECT_ID(N'dbo.Products')", connection).ExecuteScalar();
                        if (tableId == null || tableId == DBNull.Value)
                        {
                            RunSchema(connection, sqlPath);
                        }
                    }

                    resolvedConnection = garden;
                    ConnectionStringSettings settings = ConfigurationManager.ConnectionStrings["GardenProConnection"];
                    if (settings != null)
                    {
                        settings.ConnectionString = garden;
                    }
                    return;
                }
                catch
                {
                    // Келесі серверді көреміз.
                }
            }
        }

        private static void RunSchema(SqlConnection connection, string sqlPath)
        {
            if (!File.Exists(sqlPath))
            {
                return;
            }

            string text = File.ReadAllText(sqlPath, Encoding.UTF8);
            StringBuilder current = new StringBuilder();
            using (StringReader reader = new StringReader(text))
            {
                string line;
                while ((line = reader.ReadLine()) != null)
                {
                    string trimmed = line.Trim();
                    if (trimmed.Equals("GO", StringComparison.OrdinalIgnoreCase))
                    {
                        ExecuteBatch(connection, current.ToString());
                        current.Length = 0;
                        continue;
                    }
                    if (trimmed.StartsWith("IF DB_ID", StringComparison.OrdinalIgnoreCase) ||
                        trimmed.StartsWith("ALTER DATABASE", StringComparison.OrdinalIgnoreCase) ||
                        trimmed.StartsWith("DROP DATABASE", StringComparison.OrdinalIgnoreCase) ||
                        trimmed.StartsWith("CREATE DATABASE", StringComparison.OrdinalIgnoreCase) ||
                        trimmed.StartsWith("USE ", StringComparison.OrdinalIgnoreCase))
                    {
                        continue;
                    }
                    current.AppendLine(line);
                }
            }
            ExecuteBatch(connection, current.ToString());
        }

        private static void ExecuteBatch(SqlConnection connection, string sql)
        {
            string batch = sql.Trim();
            if (batch.Length == 0)
            {
                return;
            }
            using (SqlCommand command = new SqlCommand(batch, connection))
            {
                command.CommandTimeout = 60;
                command.ExecuteNonQuery();
            }
        }
    }
}
