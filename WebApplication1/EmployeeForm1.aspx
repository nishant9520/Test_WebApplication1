<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="EmployeeForm1.aspx.cs" Inherits="WebApplication1.EmployeeForm1" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <title>Employee CRUD</title>

    <!-- Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet" />

    <!-- DataTables -->
    <link href="https://cdn.datatables.net/1.13.6/css/jquery.dataTables.min.css" rel="stylesheet" />
</head>
<body>
<form runat="server">
<asp:ScriptManager runat="server" />

<div class="container mt-3">
    <h4>Employee List</h4>
    <div id="msg"></div>
    <button class="btn btn-primary mb-2" type="button" onclick="openAddModal()">Add Employee</button>

    <table id="tblEmployees" class="table table-bordered"></table>

    <!-- Modal -->
    <div class="modal fade" id="empModal">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header bg-primary text-white">
                    <h5 id="modalTitle">Add Employee</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body">
                    <input type="hidden" id="hdnEmpId" />

                    <input class="form-control mb-2" id="txtName" placeholder="Name" />
                    <input class="form-control mb-2" id="txtCity" placeholder="City" />
                    <input class="form-control mb-2" id="txtEmail" placeholder="Email" />
                    <input type="date" class="form-control mb-2" id="txtDob" />
                    <input class="form-control mb-2" id="txtContact" placeholder="Contact" />

                    <hr />
                    <h6>Experience</h6>
                    <div class="row g-2 mb-2">
                        <div class="col-md-3">
                            <input class="form-control" id="txtCompany" placeholder="Company" />
                        </div>
                        <div class="col-md-3">
                            <input type="date" class="form-control" id="txtStart" />
                        </div>
                        <div class="col-md-3">
                            <input type="date" class="form-control" id="txtEnd" />
                        </div>
                        <div class="col-md-2">
                            <input class="form-control" id="txtYears" placeholder="Years" />
                        </div>
                        <div class="col-md-1">
                            <button type="button" class="btn btn-info w-100" onclick="addExperience()">+</button>
                        </div>
                    </div>

                    <table class="table table-bordered">
                        <thead>
                            <tr>
                                <th>Company</th>
                                <th>Start Date</th>
                                <th>End Date</th>
                                <th>Years</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody id="expBody"></tbody>
                    </table>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-success" onclick="saveEmployee()">Save</button>
                    <button class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- JS -->
<script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/jquery-confirm@3.3.4/dist/jquery-confirm.min.js"></script>

<script>
    var modal;
    var experienceList = [];

    $(function () {
        modal = new bootstrap.Modal(document.getElementById('empModal'));
        loadEmployees();
    });

    function openAddModal() {
        experienceList = [];
        $('#hdnEmpId').val(0);
        $('input').val('');
        renderExp();
        $('#modalTitle').text('Add Employee');
        modal.show();
    }
    function addExperience() {
        var company = $('#txtCompany').val().trim();
        var start = $('#txtStart').val();
        var end = $('#txtEnd').val();
        var years = $('#txtYears').val().trim();

        // Required fields
        if (!company || !start || !end || !years) {
            alert('All experience fields are required');
            return;
        }

        // CompanyName: letters and spaces only
        if (!/^[A-Za-z\s]+$/.test(company)) {
            alert('Company name can contain only letters and spaces');
            return;
        }

        // Dates validation
        var startDate = new Date(start);
        var endDate = new Date(end);
        if (startDate > endDate) {
            alert('End Date cannot be earlier than Start Date');
            return;
        }

        // YearsOfExp: numeric, positive
        if (!/^\d+(\.\d+)?$/.test(years) || parseFloat(years) <= 0) {
            alert('Years of experience must be a positive number');
            return;
        }

        // Add to experience list
        experienceList.push({
            CompanyName: company,
            StartDate: start,
            EndDate: end,
            YearsOfExp: parseFloat(years)
        });

        renderExp();

        // Clear inputs
        $('#txtCompany,#txtStart,#txtEnd,#txtYears').val('');
    }


    
    function parseAspNetDate(dt) {
        if (!dt) return null;
        // If it's already a string like yyyy-MM-dd, return it
        if (/^\d{4}-\d{2}-\d{2}$/.test(dt)) return dt;
        // Convert /Date(1767205800000)/ to yyyy-MM-dd
        return new Date(parseInt(dt.replace(/\/Date\((\d+)\)\//, '$1')))
            .toISOString().split('T')[0];
    }

    function renderExp() {
        let html = '';
        $.each(experienceList, function (i, e) {
            let startDate = parseAspNetDate(e.StartDate);
            let endDate = parseAspNetDate(e.EndDate);

            html += `<tr>
                    <td>${e.CompanyName}</td>
                    <td>${startDate}</td>
                    <td>${endDate}</td>
                    <td>${e.YearsOfExp}</td>
                    <td><button class="btn btn-danger btn-sm" onclick="deleteExp(${i})">X</button></td>
                 </tr>`;
        });
        $('#expBody').html(html);
    }



    function deleteExp(index) {
        experienceList.splice(index, 1);
        renderExp();
    }
    function isLettersOnly(str) {
        return /^[A-Za-z\s]+$/.test(str);
    }



    function saveEmployee() {
        if (!$('#txtName').val() || !$('#txtEmail').val() || !$('#txtDob').val() || !$('#txtContact').val()) {
            alert('Please fill all required fields');
            return;
        }

        // Validate name and city
        if (!isLettersOnly($('#txtName').val())) {
            alert('Name can contain only letters and spaces');
            return;
        }

        if (!isLettersOnly($('#txtCity').val())) {
            alert('City can contain only letters and spaces');
            return;
        }

        // Numbers only
        var contact = $('#txtContact').val();
        if (!/^\d+$/.test(contact)) {
            alert('Contact number can contain only digits');
            return;
        }
        if (contact.length !== 10) {
            alert('Contact number must be 10 digits');
            return;
        }


        var emp = {
            EmpId: $('#hdnEmpId').val() ? parseInt($('#hdnEmpId').val()) : 0,
            Name: $('#txtName').val(),
            City: $('#txtCity').val(),
            Email: $('#txtEmail').val(),
            DOB: $('#txtDob').val(),
            ContactNo: $('#txtContact').val(),
            Experiences: experienceList.map(e => ({
                CompanyName: e.CompanyName,
                StartDate: e.StartDate || null,
                EndDate: e.EndDate || null,
                YearsOfExp: parseInt(e.YearsOfExp) || 0
            }))
        };

        $.ajax({
            type: 'POST',
            url: 'EmployeeForm1.aspx/SaveEmployee',
            data: JSON.stringify({ emp: emp }),
            contentType: 'application/json; charset=utf-8',
            dataType: 'json',
            success: function (r) {
                showMsg(1, r.d.Message);
                modal.hide();
                loadEmployees();
            },
            error: function (err) {
                console.log(err.responseText); // See real server error
                showMsg(0, 'Error saving employee');
            }
        });
    }


    function loadEmployees() {
        $.ajax({
            type: "POST",
            url: "EmployeeForm1.aspx/GetEmployees",
            data: "{}",
            contentType: "application/json",
            success: function (r) {
                $('#tblEmployees').DataTable({
                    destroy: true,
                    data: r.d,
                    columns: [
                        { title: "Name", data: "Name" },
                        { title: "City", data: "City" },
                        { title: "Email", data: "Email" },
                        { title: "DOB", data: "DOB" },
                        { title: "Contact", data: "ContactNo" },
                        {
                            title: "Actions", render: function (data, type, row) {
                                return `<button type="button" class="btn btn-sm btn-warning" onclick="editEmployee(${row.EmpId})">Edit</button>
                                        <button type="button" class="btn btn-sm btn-danger" onclick="deleteEmployee(${row.EmpId})">Delete</button>`;
                            }
                        }
                    ]
                });
            }
        });
    }

    function editEmployee(empId) {
        $.ajax({
            type: 'POST',
            url: 'EmployeeForm1.aspx/GetEmployee',
            data: JSON.stringify({ empId: empId }),
            contentType: 'application/json',
            success: function (r) {
                var emp = r.d;
                $('#hdnEmpId').val(emp.EmpId);
                $('#txtName').val(emp.Name);
                $('#txtCity').val(emp.City);
                $('#txtEmail').val(emp.Email);
                $('#txtDob').val(parseAspNetDate(emp.DOB)); // Fixed
                $('#txtContact').val(emp.ContactNo);

                experienceList = emp.Experiences.map(e => ({
                    CompanyName: e.CompanyName,
                    StartDate: parseAspNetDate(e.StartDate),
                    EndDate: parseAspNetDate(e.EndDate),
                    YearsOfExp: e.YearsOfExp
                }));
                renderExp();

                $('#modalTitle').text('Edit Employee');
                modal.show();
            }
        });
    }


    function deleteEmployee(empId) {
        $.confirm({
            title: 'Confirm!',
            content: 'Are you sure you want to delete this employee?',
            buttons: {
                confirm: function () {
                    $.ajax({
                        type: 'POST',
                        url: 'EmployeeForm1.aspx/DeleteEmployee',
                        data: JSON.stringify({ empId: empId }),
                        contentType: 'application/json',
                        success: function (r) {
                            showMsg(1, r.d.Message);
                            loadEmployees();
                        },
                        error: function () {
                            showMsg(0, 'Error deleting employee');
                        }
                    });
                },
                cancel: function () { }
            }
        });
    }

    function showMsg(status, message) {
        $('#msg').html(`<div class="alert ${status === 1 ? 'alert-success' : 'alert-danger'}">${message}</div>`);
        setTimeout(() => $('#msg').html(''), 3000);
    }

</script>
</form>
</body>
</html>
