using System;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace GardenPro.Helpers
{
    /// <summary>
    /// ADO.NET көмекшісі. Барлық сұраныстар параметрленген.
    /// </summary>
    public static class Database
    {
        public static string ConnectionString
        {
            get
            {
                if (!string.IsNullOrEmpty(DatabaseSetup.ResolvedConnection))
                {
                    return DatabaseSetup.ResolvedConnection;
                }
                ConnectionStringSettings settings = ConfigurationManager.ConnectionStrings["GardenProConnection"];
                if (settings == null || string.IsNullOrWhiteSpace(settings.ConnectionString))
                {
                    throw new InvalidOperationException("Web.config ішінде GardenProConnection жоқ. README файлын қараңыз.");
                }
                return settings.ConnectionString;
            }
        }

        public static SqlConnection Open()
        {
            SqlConnection connection = new SqlConnection(ConnectionString);
            connection.Open();
            return connection;
        }

        public static int Execute(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = Open())
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                if (parameters != null && parameters.Length > 0)
                {
                    command.Parameters.AddRange(parameters);
                }
                return command.ExecuteNonQuery();
            }
        }

        public static object Scalar(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = Open())
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                if (parameters != null && parameters.Length > 0)
                {
                    command.Parameters.AddRange(parameters);
                }
                return command.ExecuteScalar();
            }
        }

        public static DataTable Table(string sql, params SqlParameter[] parameters)
        {
            using (SqlConnection connection = Open())
            using (SqlCommand command = new SqlCommand(sql, connection))
            {
                if (parameters != null && parameters.Length > 0)
                {
                    command.Parameters.AddRange(parameters);
                }
                using (SqlDataAdapter adapter = new SqlDataAdapter(command))
                {
                    DataTable table = new DataTable();
                    adapter.Fill(table);
                    return table;
                }
            }
        }

        public static SqlParameter Param(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        public static SqlParameter Param(string name, SqlDbType type, object value)
        {
            SqlParameter parameter = new SqlParameter(name, type);
            parameter.Value = value ?? DBNull.Value;
            return parameter;
        }

        public static int ToInt(object value, int fallback)
        {
            if (value == null || value == DBNull.Value)
            {
                return fallback;
            }
            return Convert.ToInt32(value);
        }

        public static decimal ToDecimal(object value)
        {
            if (value == null || value == DBNull.Value)
            {
                return 0m;
            }
            return Convert.ToDecimal(value);
        }
    }
}
