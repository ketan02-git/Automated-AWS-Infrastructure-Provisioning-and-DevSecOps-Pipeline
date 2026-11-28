
from flask import (
    Blueprint,
    current_app,
    render_template,
    request,
    redirect,
    url_for,
    flash,
    jsonify
)

main = Blueprint("main", __name__)


@main.route("/")
def home():
    return render_template("index.html")


@main.route("/register", methods=["POST"])
def register_employee():

    name = request.form.get("name", "").strip()
    designation = request.form.get("designation", "").strip()
    company = request.form.get("company", "").strip()
    city = request.form.get("city", "").strip()

    if not all([name, designation, company, city]):
        flash("All fields are required.", "error")
        return redirect(url_for("main.home"))

    if any(len(value) > 100 for value in [
        name, designation, company, city
    ]):
        flash("Each field must be 100 characters or fewer.", "error")
        return redirect(url_for("main.home"))

    try:
        employee = current_app.db.create_employee(
            name=name,
            designation=designation,
            company=company,
            city=city
        )

        flash(
            f"Employee registered successfully! ID: {employee['employee_id']}",
            "success"
        )

    except Exception:
        current_app.logger.exception("Employee registration failed")
        flash("Unable to register employee. Please try again.", "error")

    return redirect(url_for("main.home"))


@main.route("/employees")
def employees():

    try:
        employee_list = current_app.db.get_all_employees()

        search_id = request.args.get("employee_id", "").strip()

        if search_id:
            employee = current_app.db.get_employee_by_id(search_id)
            employee_list = [employee] if employee else []

        return render_template(
            "employees.html",
            employees=employee_list,
            search_id=search_id
        )

    except Exception:
        current_app.logger.exception("Unable to retrieve employees")
        return "Unable to retrieve employee records", 500


@main.route("/api/employee/<employee_id>")
def get_employee(employee_id):

    try:
        employee = current_app.db.get_employee_by_id(employee_id)

        if not employee:
            return jsonify({
                "error": "Employee not found"
            }), 404

        return jsonify(employee)

    except Exception:
        current_app.logger.exception("Employee lookup failed")
        return jsonify({
            "error": "Unable to retrieve employee"
        }), 500


@main.route("/health")
def health():

    return jsonify({
        "status": "healthy",
        "application": "employee-portal"
    }), 200
