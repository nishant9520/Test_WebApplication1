using System;
using System.Data;
using System.Data.SqlClient;
using System.Configuration;

namespace WebApplication1.DB
{
    public class EmployeeDB : IDisposable
    {
        private SqlConnection _con;

        public EmployeeDB()
        {
            // Make sure you have a connection string in web.config named "EmployeeDB_Nishant"
            string connStr = ConfigurationManager.ConnectionStrings["EmployeeDB_Nishant"].ConnectionString;
            _con = new SqlConnection(connStr);
        }

        // Get DataTable or DataSet from SP
        public DataSet GetData(string spName, SqlParameter[] parameters = null)
        {
            DataSet ds = new DataSet();
            using (SqlCommand cmd = new SqlCommand(spName, _con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);

                using (SqlDataAdapter da = new SqlDataAdapter(cmd))
                {
                    da.Fill(ds);
                }
            }
            return ds;
        }

        // Execute SP for insert/update/delete
        public int Execute(string spName, SqlParameter[] parameters)
        {
            using (SqlCommand cmd = new SqlCommand(spName, _con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                if (parameters != null)
                    cmd.Parameters.AddRange(parameters);

                if (_con.State != ConnectionState.Open)
                    _con.Open();

                int rows = cmd.ExecuteNonQuery();
                return rows;
            }
        }

        public void Dispose()
        {
            if (_con != null)
            {
                if (_con.State == ConnectionState.Open)
                    _con.Close();
                _con.Dispose();
            }
        }
    }
}
