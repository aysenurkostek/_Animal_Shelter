
from db import get_connection

try:
    connection = get_connection()

    with connection.cursor() as cursor:
        cursor.execute("SELECT COUNT(*) AS total FROM Animal")
        result = cursor.fetchone()

        print("Database connection successful!")
        print("Total animals:", result["total"])

    connection.close()

except Exception as error:
    print("Database connection failed!")
    print(error)
