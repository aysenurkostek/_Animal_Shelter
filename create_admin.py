
from getpass import getpass
from werkzeug.security import generate_password_hash
from db import get_connection

print("PAWHAVEN - CREATE ADMIN ACCOUNT")

username = input("Username: ").strip()
password = getpass("Password: ")
confirm = getpass("Confirm password: ")

if not username or len(username) > 80:
    print("Invalid username.")

elif len(password) < 12:
    print("Password must have at least 12 characters.")

elif password != confirm:
    print("Passwords do not match.")

else:
    connection = get_connection()

    try:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT user_id FROM UserAccount WHERE username = %s",
                (username,)
            )

            if cursor.fetchone():
                print("Username already exists.")

            else:
                hashed_password = generate_password_hash(password)

                cursor.execute("""
                    INSERT INTO UserAccount
                    (username, password_hash, role, is_active)
                    VALUES (%s, %s, 'admin', TRUE)
                """, (username, hashed_password))

                connection.commit()
                print("Admin account created successfully!")

    finally:
        connection.close()
