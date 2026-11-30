import psycopg2


def get_orders(customer_id):

    # Check whether customer_id is a number
    try:
        customer_id = int(customer_id)
    except ValueError:
        return []

    # Connect to PostgreSQL database
    conn = psycopg2.connect(
        host="localhost",
        database="postgres",
        user="postgres",
        password="Manoj@10$",
        port="5432"
    )

    cursor = conn.cursor()

    # Parameterised SQL query
    query = """
        SELECT *
        FROM big_orders
        WHERE customer_id = %s
    """

    cursor.execute(query, (customer_id,))

    orders = cursor.fetchall()

    cursor.close()
    conn.close()

    return orders


# Test normal input
orders = get_orders(1)
print("Customer 1 orders:", len(orders))

# Test SQL injection input
orders = get_orders("1 OR 1=1")
print("Injection input '1 OR 1=1' ->", len(orders), "rows")