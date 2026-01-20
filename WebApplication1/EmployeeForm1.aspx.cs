using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Web.Services;
using WebApplication1.DB;
using WebApplication1.Models;

namespace WebApplication1
{
    public partial class EmployeeForm1 : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e) { }

        [WebMethod]
        public static List<Employee> GetEmployees()
        {
            using (var db = new EmployeeDB())
            {
                DataTable dt = db.GetData("SP_GetEmployees").Tables[0];
                return dt.AsEnumerable().Select(r => new Employee
                {
                    EmpId = r.Field<int>("EmpId"),
                    Name = r["Name"].ToString(),
                    City = r["City"].ToString(),
                    Email = r["Email"].ToString(),
                    DOB = r.IsNull("DOB") ? "" : r.Field<DateTime>("DOB").ToString("yyyy-MM-dd"),
                    ContactNo = r["ContactNo"].ToString()
                }).ToList();

            }
        }

        [WebMethod]
        public static Employee GetEmployee(int empId)
        {
            using (var db = new EmployeeDB())
            {
                DataSet ds = db.GetData("SP_GetEmployeeExperience", new[] { new SqlParameter("@EmpId", empId) });

                return ds.Tables[0].AsEnumerable().Select(r => new Employee
                {
                    EmpId = r.Field<int>("EmpId"),
                    Name = r["Name"].ToString(),
                    City = r["City"].ToString(),
                    Email = r["Email"].ToString(),
                    DOB = r.IsNull("DOB") ? "" : r.Field<DateTime>("DOB").ToString("yyyy-MM-dd"),
                    ContactNo = r["ContactNo"].ToString(),
                    Experiences = ds.Tables[1].AsEnumerable().Select(e => new Experience
                    {
                        CompanyName = e["CompanyName"].ToString(),
                        StartDate = e.Field<DateTime>("StartDate"),
                        EndDate = e.Field<DateTime>("EndDate"),
                        YearsOfExp = e.Field<int>("YearsOfExp")
                    }).ToList()
                }).FirstOrDefault();
            }
        }

        [WebMethod]
        public static ResultData SaveEmployee(Employee emp)
        {
            var r = new ResultData();
            using (var db = new EmployeeDB())
            {
                SqlParameter[] p =
                {
                    new SqlParameter("@EmpId", emp.EmpId){Direction=ParameterDirection.InputOutput},
                    new SqlParameter("@Name", emp.Name),
                    new SqlParameter("@City", emp.City),
                    new SqlParameter("@Email", emp.Email),
                    new SqlParameter("@DOB", emp.DOB),
                    new SqlParameter("@ContactNo", emp.ContactNo),
                    new SqlParameter("@Status", SqlDbType.Int){Direction=ParameterDirection.Output},
                    new SqlParameter("@Message", SqlDbType.NVarChar,200){Direction=ParameterDirection.Output}
                };

                db.Execute("SP_SaveEmployee", p);
                int empId = Convert.ToInt32(p[0].Value);

                // Delete existing experiences and save new ones
                db.Execute("SP_DeleteExperience", new[] { new SqlParameter("@EmpId", empId) });

                foreach (var e in emp.Experiences)
                {
                    db.Execute("SP_SaveExperience", new[]
                    {
                        new SqlParameter("@EmpId", empId),
                        new SqlParameter("@CompanyName", e.CompanyName),
                        new SqlParameter("@StartDate", e.StartDate),
                        new SqlParameter("@EndDate", e.EndDate),
                        new SqlParameter("@YearsOfExp", e.YearsOfExp)
                    });
                }

                r.Status = 1;
                r.Message = p[7].Value.ToString();
            }
            return r;
        }

        [WebMethod]
        public static ResultData DeleteEmployee(int empId)
        {
            var r = new ResultData();
            using (var db = new EmployeeDB())
            {
                db.Execute("SP_DeleteEmployee", new[] { new SqlParameter("@EmpId", empId) });
                r.Status = 1;
                r.Message = "Employee deleted successfully";
            }
            return r;
        }
    }
}
