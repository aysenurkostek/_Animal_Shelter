# 🐾 PawHaven — Animal Care and Shelter Management System

**PawHaven** is a web-based Animal Care and Shelter Management System developed with **Python (Flask)** and **MySQL** for the **SWE307 – Software Systems Analysis and Design** term project at **Istinye University**. It centralizes daily shelter operations—including animal profiles, medical treatments, daily care logs, financial donations, and online pet adoption applications—within a clean, role-based web interface.

---

## ✨ Key Features

### 🛡️ Role-Based Access Control & Security
* **Two Distinct Roles:** `Admin` (shelter staff/administrators) and `Adopter` (prospective pet adopters).
* **Route Protection:** Administrative endpoints (such as `/animals`) strictly enforce role authorization and return **HTTP 403 Access Denied** when accessed by Adopter accounts.
* **Session & CSRF Protection:** Configured with environment-based secret keys (`.env`), `HttpOnly` and `SameSite` session cookies, and CSRF token verification on state-changing `POST` requests (such as `/logout`).

### 👩‍💼 Admin Dashboard & Management Modules
* **Live Shelter Overview:** Real-time metrics displaying total animals, adoption applications, medical records, and cumulative donations (`TL`).
* **Animal Management (`/animals`):** Create, view, and update animal profiles (species, breed, age, health status, and adoption status).
* **Adoption Applications:** Review incoming adopter applications and approve or reject requests with automatic status synchronization.
* **Medical Records:** Log veterinary diagnoses, treatments, and vaccination histories linked to animals and staff.
* **Daily Care Records:** Track routine shelter activities such as feeding, cleaning, grooming, and walking.
* **Donation Management:** Record donor contributions, payment methods, and monitor total shelter funds.

### 🏡 Adopter Portal
* **Adopter Dashboard (`/adopter`):** Personalized overview and navigation for prospective adopters.
* **Find Animals (`/adopter/animals`):** Browse available animals waiting for adoption with species, breed, and shelter details.
* **Online Adoption Application (`/adopter/apply/<animal_id>`):** Submit adoption requests directly online.
* **Application Tracking (`/adopter/applications`):** Monitor submitted applications and live decision statuses (`Pending`, `Approved`, `Rejected`).

---

## 🛠️ Tech Stack

* **Backend:** Python 3.14, Flask 3.1.3, Werkzeug 3.1.9
* **Database:** MySQL (`animal_shelter` relational database with 9 normalized tables)
* **Frontend:** HTML5, CSS3 (Jinja2 Templates with Pastel Pink, Blue & Yellow UI Theme)
* **Configuration & Security:** `python-dotenv`, `mysql-connector-python` / `PyMySQL`, CSRF token protection

---

## 🗄️ Database Architecture (9 Entities)

The relational MySQL schema (`animal_shelter`) enforces referential integrity across 9 core tables:

1. `UserAccount` — Authentication credentials and role assignments (`admin` / `adopter`)
2. `Adopter` — Prospective adopter profiles linked via foreign key (`fk_adopter_user`)
3. `Shelter` — Shelter branches, locations, and capacities
4. `Staff` — Shelter employees and veterinarians
5. `Animal` — Rescued animal profiles and availability statuses
6. `MedicalRecord` — Diagnoses, treatments, and vaccination logs
7. `CareRecord` — Daily feeding, cleaning, grooming, and exercise logs
8. `AdoptionApplication` — Adopter requests and administrative approval statuses
9. `Donation` — Financial contributions and donor records

---

## 📂 Project Structure

```text
_Animal_Shelter/
├── app.py                 # Main Flask application, routes, RBAC & CSRF logic
├── db.py                  # MySQL database connection helper
├── create_admin.py        # Utility script to initialize admin credentials
├── static/
│   └── pastel.css         # Custom pastel UI stylesheet
├── templates/             # Jinja2 HTML templates (Admin & Adopter views)
├── screenshots/           # Application verification screenshots
├── .gitignore             # Excludes .venv, __pycache__, and .env secrets
└── README.md              # Project documentation

🚀 Local Setup & Installation
1. Clone the Repository
git clone [https://github.com/aysenurkostek/_Animal_Shelter.git](https://github.com/aysenurkostek/_Animal_Shelter.git)
cd _Animal_Shelter

2. Create and Activate a Virtual Environment
python3 -m venv .venv
source .venv/bin/activate   # On Windows: .venv\Scripts\activate

3. Install Dependencies
pip install flask mysql-connector-python python-dotenv

4. Configure Environment Variables
Create a .env file in the root directory and add your local MySQL credentials and Flask secret key:

SECRET_KEY=your_secret_key_here
DB_HOST=127.0.0.1
DB_USER=root
DB_PASSWORD=your_mysql_password
DB_NAME=animal_shelter

5. Initialize the Database & Run the Server
Ensure your local MySQL server is running and the animal_shelter schema is imported, then start Flask on port 5001:

python3 -m flask --app app run --port 5001

👥 Project Team
Ayşenur Köstek (2309011093) — Group Leader, Backend Developer, Database & Security Engineer
Ada Güler (2309011068) — UX/UI Designer & Business Analyst
Çağakan Katırcılar (2309111071) — Project Manager & Value / Finance Analyst


