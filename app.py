
import os
from dotenv import load_dotenv
from flask import session
from werkzeug.security import check_password_hash

import re
import secrets
from pymysql.err import IntegrityError
from werkzeug.security import generate_password_hash


from flask import Flask, render_template, request, redirect, url_for
from db import get_connection

app = Flask(__name__)

load_dotenv()

app.config["SECRET_KEY"] = os.getenv("FLASK_SECRET_KEY")

if not app.config["SECRET_KEY"]:
    raise RuntimeError("FLASK_SECRET_KEY is missing from .env")

app.config["SESSION_COOKIE_HTTPONLY"] = True
app.config["SESSION_COOKIE_SAMESITE"] = "Lax"
def generate_csrf_token():
    if "_csrf_token" not in session:
        session["_csrf_token"] = secrets.token_urlsafe(32)
    return session["_csrf_token"]


app.jinja_env.globals["csrf_token"] = generate_csrf_token




@app.route("/")
def home():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT COUNT(*) AS total FROM Animal"
            )
            total_animals = cursor.fetchone()["total"]

            cursor.execute(
                "SELECT COUNT(*) AS total FROM AdoptionApplication"
            )
            total_adoptions = cursor.fetchone()["total"]

            cursor.execute(
                "SELECT COUNT(*) AS total FROM MedicalRecord"
            )
            total_medical = cursor.fetchone()["total"]

            cursor.execute(
                "SELECT COALESCE(SUM(amount), 0) AS total FROM Donation"
            )
            total_donations = cursor.fetchone()["total"]

    finally:
        connection.close()

    return render_template(
        "index.html",
        total_animals=total_animals,
        total_adoptions=total_adoptions,
        total_medical=total_medical,
        total_donations=total_donations
    )



@app.route("/animals")
def animals():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    Animal.animal_id,
                    Animal.name,
                    Animal.species,
                    Animal.breed,
                    Animal.health_status,
                    Animal.adoption_status,
                    Shelter.name AS shelter_name
                FROM Animal
                LEFT JOIN Shelter
                ON Animal.shelter_id = Shelter.shelter_id
                ORDER BY Animal.animal_id
            """)

            animal_list = cursor.fetchall()

    finally:
        connection.close()

    return render_template(
        "animals.html",
        animals=animal_list
    )


@app.route("/animals/add", methods=["GET", "POST"])
def add_animal():
    connection = get_connection()

    try:
        if request.method == "POST":
            name = request.form["name"]
            species = request.form["species"]
            breed = request.form["breed"]
            sex = request.form["sex"]
            birth_date = request.form["date_of_birth"]
            intake_date = request.form["intake_date"]
            shelter_id = request.form["shelter_id"]

            if birth_date > intake_date:
                return "Birth date cannot be after intake date."

            with connection.cursor() as cursor:
                cursor.execute(
                    "SELECT COALESCE(MAX(animal_id), 0) + 1 AS next_id FROM Animal"
                )
                next_id = cursor.fetchone()["next_id"]

                cursor.execute("""
                    INSERT INTO Animal
                    (animal_id, shelter_id, name, species,
                     breed, sex, date_of_birth, intake_date,
                     health_status, adoption_status)
                    VALUES (%s, %s, %s, %s, %s,
                            %s, %s, %s, %s, %s)
                """, (
                    next_id, shelter_id, name, species,
                    breed, sex, birth_date, intake_date,
                    "Healthy", "Available"
                ))

            connection.commit()
            return redirect(url_for("animals"))

        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT shelter_id, name FROM Shelter ORDER BY name"
            )
            shelters = cursor.fetchall()

        return render_template(
            "add_animal.html",
            shelters=shelters
        )

    finally:
        connection.close()



@app.route("/animals/edit/<int:animal_id>", methods=["GET", "POST"])
def edit_animal(animal_id):
    connection = get_connection()

    try:
        if request.method == "POST":
            name = request.form["name"].strip()
            breed = request.form["breed"].strip()

            if not name or not breed:
                return "Name and breed cannot be empty.", 400

            with connection.cursor() as cursor:
                cursor.execute("""
                    UPDATE Animal
                    SET name = %s, breed = %s
                    WHERE animal_id = %s
                """, (name, breed, animal_id))

            connection.commit()
            return redirect(url_for("animals"))

        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT animal_id, name, species, breed
                FROM Animal
                WHERE animal_id = %s
            """, (animal_id,))

            animal = cursor.fetchone()

        if animal is None:
            return "Animal not found.", 404

        return render_template(
            "edit_animal.html",
            animal=animal
        )

    finally:
        connection.close()

@app.route("/adoptions")
def adoptions():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    AdoptionApplication.application_id,
                    Animal.name AS animal_name,
                    Adopter.full_name AS adopter_name,
                    AdoptionApplication.application_date,
                    AdoptionApplication.status,
                    AdoptionApplication.decision_date
                FROM AdoptionApplication
                INNER JOIN Animal
                ON AdoptionApplication.animal_id = Animal.animal_id
                INNER JOIN Adopter
                ON AdoptionApplication.adopter_id = Adopter.adopter_id
                ORDER BY AdoptionApplication.application_id
            """)

            applications = cursor.fetchall()

    finally:
        connection.close()

    return render_template(
        "adoptions.html",
        applications=applications
    )

@app.route("/adoptions/<int:application_id>/decision",
           methods=["POST"])
def adoption_decision(application_id):

    decision = request.form.get("decision")

    if decision not in ["Approved", "Rejected"]:
        return "Invalid decision.", 400

    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    aa.animal_id,
                    aa.status,
                    a.adoption_status
                FROM AdoptionApplication AS aa
                INNER JOIN Animal AS a
                ON aa.animal_id = a.animal_id
                WHERE aa.application_id = %s
                FOR UPDATE
            """, (application_id,))

            application = cursor.fetchone()

            if application is None:
                return "Application not found.", 404

            if application["status"] != "Pending":
                return "Application already reviewed.", 400

            if (decision == "Approved"
                    and application["adoption_status"] != "Available"):
                return "Animal is not available.", 400

            cursor.execute("""
                UPDATE AdoptionApplication
                SET status = %s,
                    decision_date = CURDATE()
                WHERE application_id = %s
            """, (decision, application_id))

            if decision == "Approved":
                cursor.execute("""
                    UPDATE Animal
                    SET adoption_status = 'Adopted'
                    WHERE animal_id = %s
                """, (application["animal_id"],))

        connection.commit()

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()

    return redirect(url_for("adoptions"))

@app.route("/medical")
def medical_records():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    MedicalRecord.medical_record_id,
                    Animal.name AS animal_name,
                    Staff.full_name AS staff_name,
                    MedicalRecord.record_date,
                    MedicalRecord.diagnosis,
                    MedicalRecord.treatment,
                    MedicalRecord.vaccination_status,
                    MedicalRecord.notes
                FROM MedicalRecord
                INNER JOIN Animal
                ON MedicalRecord.animal_id = Animal.animal_id
                INNER JOIN Staff
                ON MedicalRecord.staff_id = Staff.staff_id
                ORDER BY MedicalRecord.medical_record_id
            """)

            records = cursor.fetchall()

    finally:
        connection.close()

    return render_template(
        "medical.html",
        records=records
    )

@app.route("/medical/add", methods=["GET", "POST"])
def add_medical_record():
    connection = get_connection()

    try:
        if request.method == "POST":
            animal_id = request.form["animal_id"]
            staff_id = request.form["staff_id"]
            record_date = request.form["record_date"]
            diagnosis = request.form["diagnosis"].strip()
            treatment = request.form["treatment"].strip()
            vaccination_status = request.form["vaccination_status"].strip()
            notes = request.form["notes"].strip()

            if not diagnosis or not treatment or not vaccination_status:
                return "Please complete all required fields.", 400

            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT COALESCE(MAX(medical_record_id), 0) + 1
                    AS next_id
                    FROM MedicalRecord
                """)
                next_id = cursor.fetchone()["next_id"]

                cursor.execute("""
                    INSERT INTO MedicalRecord
                    (medical_record_id, animal_id, staff_id,
                     record_date, diagnosis, treatment,
                     vaccination_status, notes)
                    VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                """, (
                    next_id, animal_id, staff_id,
                    record_date, diagnosis, treatment,
                    vaccination_status, notes
                ))

            connection.commit()
            return redirect(url_for("medical_records"))

        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT animal_id, name
                FROM Animal
                ORDER BY name
            """)
            animals = cursor.fetchall()

            cursor.execute("""
                SELECT staff_id, full_name
                FROM Staff
                ORDER BY full_name
            """)
            staff = cursor.fetchall()

        return render_template(
            "add_medical.html",
            animals=animals,
            staff=staff
        )

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()

@app.route("/donations")
def donations():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    Donation.donation_id,
                    Donation.donor_name,
                    Donation.amount,
                    Donation.donation_date,
                    Donation.payment_method,
                    Shelter.name AS shelter_name
                FROM Donation
                INNER JOIN Shelter
                ON Donation.shelter_id = Shelter.shelter_id
                ORDER BY Donation.donation_id
            """)

            donation_list = cursor.fetchall()

            cursor.execute("""
                SELECT
                    COALESCE(SUM(amount), 0) AS total
                FROM Donation
            """)

            total_donations = cursor.fetchone()["total"]

    finally:
        connection.close()

    return render_template(
        "donations.html",
        donations=donation_list,
        total=total_donations
    )

@app.route("/donations/add", methods=["GET", "POST"])
def add_donation():
    from decimal import Decimal, InvalidOperation

    connection = get_connection()

    try:
        if request.method == "POST":
            donor_name = request.form["donor_name"].strip()
            donation_date = request.form["donation_date"]
            payment_method = request.form["payment_method"]
            shelter_id = request.form["shelter_id"]

            try:
                amount = Decimal(request.form["amount"])
            except InvalidOperation:
                return "Invalid donation amount.", 400

            if not donor_name or not amount.is_finite() or amount <= 0:
                return "Please enter a valid donation.", 400

            if payment_method not in ["Cash", "Card", "Bank Transfer"]:
                return "Invalid payment method.", 400

            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT COALESCE(MAX(donation_id), 0) + 1
                    AS next_id
                    FROM Donation
                """)
                next_id = cursor.fetchone()["next_id"]

                cursor.execute("""
                    INSERT INTO Donation
                    (donation_id, shelter_id, donor_name,
                     amount, donation_date, payment_method)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, (
                    next_id, shelter_id, donor_name,
                    amount, donation_date, payment_method
                ))

            connection.commit()
            return redirect(url_for("donations"))

        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT shelter_id, name
                FROM Shelter
                ORDER BY name
            """)
            shelters = cursor.fetchall()

        return render_template(
            "add_donation.html",
            shelters=shelters
        )

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()


@app.route("/care")
def care_records():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    CareRecord.care_record_id,
                    Animal.name AS animal_name,
                    Staff.full_name AS staff_name,
                    CareRecord.care_date,
                    CareRecord.care_type,
                    CareRecord.notes
                FROM CareRecord
                INNER JOIN Animal
                ON CareRecord.animal_id = Animal.animal_id
                INNER JOIN Staff
                ON CareRecord.staff_id = Staff.staff_id
                ORDER BY CareRecord.care_record_id
            """)

            records = cursor.fetchall()

    finally:
        connection.close()

    return render_template(
        "care.html",
        records=records
    )

@app.route("/care/add", methods=["GET", "POST"])
def add_care_record():
    connection = get_connection()

    try:
        if request.method == "POST":
            animal_id = request.form["animal_id"]
            staff_id = request.form["staff_id"]
            care_date = request.form["care_date"]
            care_type = request.form["care_type"].strip()
            notes = request.form["notes"].strip()

            if not care_type:
                return "Please enter a care type.", 400

            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT COALESCE(MAX(care_record_id), 0) + 1
                    AS next_id
                    FROM CareRecord
                """)
                next_id = cursor.fetchone()["next_id"]

                cursor.execute("""
                    INSERT INTO CareRecord
                    (care_record_id, animal_id, staff_id,
                     care_date, care_type, notes)
                    VALUES (%s, %s, %s, %s, %s, %s)
                """, (
                    next_id, animal_id, staff_id,
                    care_date, care_type, notes
                ))

            connection.commit()
            return redirect(url_for("care_records"))

        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT animal_id, name
                FROM Animal
                ORDER BY name
            """)
            animals = cursor.fetchall()

            cursor.execute("""
                SELECT staff_id, full_name
                FROM Staff
                ORDER BY full_name
            """)
            staff = cursor.fetchall()

        return render_template(
            "add_care.html",
            animals=animals,
            staff=staff
        )

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()


@app.route("/login", methods=["GET", "POST"])
def login():
    error = None

    if request.method == "POST":
        username = request.form.get("username", "").strip()
        password = request.form.get("password", "")

        connection = get_connection()

        try:
            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT user_id, username, password_hash,
                           role, is_active
                    FROM UserAccount
                    WHERE username = %s
                """, (username,))

                user = cursor.fetchone()

        finally:
            connection.close()

        if user and user["is_active"] and check_password_hash(
            user["password_hash"], password
        ):
            session.clear()
            session["user_id"] = user["user_id"]
            session["role"] = user["role"]

            
            if user["role"] == "adopter":
                return redirect(url_for("adopter_home"))

            return redirect(url_for("home"))


        error = "Invalid username or password."

    return render_template("login.html", error=error)




@app.before_request
def check_user_access():

    # Public pages
    if request.endpoint in ("login", "register", "static"):
        return

    if request.endpoint is None:
        return

    # Check if user is logged in
    if "user_id" not in session:
        return redirect(url_for("login"))
    
    if request.endpoint == "logout":
        return


    # Adopter users can access their own dashboard

    if request.endpoint in (
    "adopter_home",
    "adopter_animals",
    "apply_adoption",
    "my_applications",
    "my_profile"
):
        if session.get("role") != "adopter":
            return "Access denied.", 403
        return

    # Management pages are for admin and staff only
    if session.get("role") not in ("admin", "staff"):
        return "Access denied.", 403


@app.route("/register", methods=["GET", "POST"])
def register():
    token = session.get("register_token")

    if not token:
        token = secrets.token_urlsafe(32)
        session["register_token"] = token

    error = None

    if request.method == "POST":
        submitted_token = request.form.get("register_token", "")

        if not secrets.compare_digest(submitted_token, token):
            return "Invalid form request.", 400

        full_name = request.form.get("full_name", "").strip()
        username = request.form.get("username", "").strip()
        email = request.form.get("email", "").strip().lower()
        password = request.form.get("password", "")
        confirm = request.form.get("confirm_password", "")

        if not full_name or len(full_name) > 120:
            error = "Please enter a valid full name."

        elif not re.fullmatch(r"[A-Za-z0-9_]{3,30}", username):
            error = "Username must be 3-30 letters, numbers or underscores."

        elif len(email) > 190 or not re.fullmatch(
            r"[^@\s]+@[^@\s]+\.[^@\s]+", email
        ):
            error = "Please enter a valid email address."

        elif len(password) < 12:
            error = "Password must have at least 12 characters."

        elif password != confirm:
            error = "Passwords do not match."

        else:
            connection = get_connection()

            try:
                with connection.cursor() as cursor:
                    cursor.execute("""
                        SELECT user_id
                        FROM UserAccount
                        WHERE username = %s OR email = %s
                    """, (username, email))

                    if cursor.fetchone():
                        error = "Username or email already exists."

                    else:
                        password_hash = generate_password_hash(password)

                        cursor.execute("""
                            INSERT INTO UserAccount
                            (username, password_hash, role,
                             is_active, full_name, email)
                            VALUES (%s, %s, 'adopter', TRUE, %s, %s)
                        """, (
                            username, password_hash,
                            full_name, email
                        ))

                        connection.commit()
                        session.pop("register_token", None)

                        return redirect(url_for("login"))

            except IntegrityError:
                connection.rollback()
                error = "Username or email already exists."

            finally:
                connection.close()

    return render_template(
        "register.html",
        error=error,
        registration_token=token
    )


@app.route("/adopter")
def adopter_home():
    return render_template("adopter_home.html")

@app.route("/adopter/animals")
def adopter_animals():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    Animal.animal_id,
                    Animal.name,
                    Animal.species,
                    Animal.breed,
                    Shelter.name AS shelter_name
                FROM Animal
                LEFT JOIN Shelter
                ON Animal.shelter_id = Shelter.shelter_id
                WHERE Animal.adoption_status = 'Available'
                ORDER BY Animal.animal_id
            """)

            animals = cursor.fetchall()

    finally:
        connection.close()

    return render_template(
        "adopter_animals.html",
        animals=animals
    )

@app.route("/adopter/apply/<int:animal_id>", methods=["GET", "POST"])
def apply_adoption(animal_id):
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT animal_id, name, species, adoption_status
                FROM Animal
                WHERE animal_id = %s
            """, (animal_id,))
            animal = cursor.fetchone()

        if animal is None:
            return "Animal not found.", 404

        if animal["adoption_status"] != "Available":
            return "This animal is not available.", 400

        if "adoption_token" not in session:
            session["adoption_token"] = secrets.token_urlsafe(32)

        if request.method == "POST":
            token = request.form.get("adoption_token", "")

            if not secrets.compare_digest(
                token, session["adoption_token"]
            ):
                return "Invalid form request.", 400

            phone = request.form.get("phone", "").strip()
            address = request.form.get("address", "").strip()
            home_type = request.form.get("home_type", "")
            experience = request.form.get("experience", "")

            if not phone or not address:
                return "Please complete all fields.", 400

            if home_type not in ("Apartment", "House", "Other"):
                return "Invalid home type.", 400

            if experience not in ("Yes", "No"):
                return "Invalid experience information.", 400

            with connection.cursor() as cursor:
                cursor.execute("""
                    SELECT user_id, full_name, email
                    FROM UserAccount
                    WHERE user_id = %s
                    AND role = 'adopter'
                    AND is_active = TRUE
                """, (session["user_id"],))
                user = cursor.fetchone()

                if user is None:
                    return "Account not found.", 403

                cursor.execute("""
                    SELECT adoption_status
                    FROM Animal
                    WHERE animal_id = %s
                    FOR UPDATE
                """, (animal_id,))
                current_animal = cursor.fetchone()

                if current_animal["adoption_status"] != "Available":
                    return "Animal is no longer available.", 400

                cursor.execute("""
                    SELECT adopter_id
                    FROM Adopter
                    WHERE user_id = %s
                """, (user["user_id"],))
                adopter = cursor.fetchone()

                if adopter is None:
                    cursor.execute("""
                        SELECT COALESCE(MAX(adopter_id), 0) + 1
                        AS next_id FROM Adopter
                    """)
                    adopter_id = cursor.fetchone()["next_id"]

                    cursor.execute("""
                        INSERT INTO Adopter
                        (adopter_id, user_id, full_name,
                         email, phone, address,
                         home_type, experience)
                        VALUES (%s, %s, %s, %s, %s, %s, %s, %s)
                    """, (
                        adopter_id, user["user_id"],
                        user["full_name"], user["email"],
                        phone, address, home_type, experience
                    ))
                else:
                    adopter_id = adopter["adopter_id"]

                    cursor.execute("""
                        UPDATE Adopter
                        SET phone = %s, address = %s,
                            home_type = %s, experience = %s
                        WHERE adopter_id = %s
                    """, (
                        phone, address, home_type,
                        experience, adopter_id
                    ))

                cursor.execute("""
                    SELECT COUNT(*) AS total
                    FROM AdoptionApplication
                    WHERE animal_id = %s
                    AND adopter_id = %s
                    AND status IN ('Pending', 'Approved')
                """, (animal_id, adopter_id))

                if cursor.fetchone()["total"] > 0:
                    connection.rollback()
                    return "You already applied for this animal.", 400

                cursor.execute("""
                    SELECT COALESCE(MAX(application_id), 0) + 1
                    AS next_id FROM AdoptionApplication
                """)
                application_id = cursor.fetchone()["next_id"]

                cursor.execute("""
                    INSERT INTO AdoptionApplication
                    (application_id, animal_id, adopter_id,
                     application_date, status, decision_date)
                    VALUES (%s, %s, %s, CURDATE(), 'Pending', NULL)
                """, (
                    application_id, animal_id, adopter_id
                ))

            connection.commit()

            return redirect(
                url_for("adopter_animals", applied="1")
            )

        return render_template(
            "apply_adoption.html",
            animal=animal,
            adoption_token=session["adoption_token"]
        )

    except Exception:
        connection.rollback()
        raise

    finally:
        connection.close()


@app.route("/adopter/applications")
def my_applications():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    aa.application_id,
                    a.name AS animal_name,
                    a.species,
                    aa.application_date,
                    aa.status,
                    aa.decision_date
                FROM AdoptionApplication AS aa
                INNER JOIN Animal AS a
                    ON aa.animal_id = a.animal_id
                INNER JOIN Adopter AS ad
                    ON aa.adopter_id = ad.adopter_id
                WHERE ad.user_id = %s
                ORDER BY aa.application_id DESC
            """, (session["user_id"],))

            applications = cursor.fetchall()

    finally:
        connection.close()

    return render_template(
        "my_applications.html",
        applications=applications
    )

@app.route("/logout", methods=["POST"])
def logout():
    submitted_token = request.form.get("csrf_token")
    session_token = session.get("_csrf_token")

    if (
        not submitted_token
        or not session_token
        or not secrets.compare_digest(submitted_token, session_token)
    ):
        return "Invalid CSRF token", 400

    session.clear()
    return redirect(url_for("login"))

@app.route("/adopter/profile")
def my_profile():
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute("""
                SELECT
                    username,
                    full_name,
                    email,
                    created_at
                FROM UserAccount
                WHERE user_id = %s
                AND role = 'adopter'
                AND is_active = TRUE
            """, (session["user_id"],))

            user = cursor.fetchone()

    finally:
        connection.close()

    if user is None:
        return "User not found.", 404

    return render_template(
        "my_profile.html",
        user=user
    )

if __name__ == "__main__":
    app.run(debug=True)
