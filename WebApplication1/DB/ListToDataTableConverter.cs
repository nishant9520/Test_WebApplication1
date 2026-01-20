using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Reflection;
using System.Web;

namespace WebApplication1.DB
{
    public static class ListToDataTableConverter
    {
        public static List<T> DataTableToList<T>(this DataTable dt) where T : new()
        {
            List<T> list = new List<T>();

            foreach (DataRow row in dt.Rows)
            {
                T obj = new T();
                foreach (var prop in typeof(T).GetProperties())
                {
                    if (dt.Columns.Contains(prop.Name) && row[prop.Name] != DBNull.Value)
                        prop.SetValue(obj, row[prop.Name]);
                }
                list.Add(obj);
            }
            return list;
        }

    }

}