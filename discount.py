#комментарий
import psycopg
from psycopg import Error as PsycopgError
from datetime import datetime, timedelta


DB_CONFIG = {
    "host": "localhost",
    "port": "5432",
    "dbname": "opticworld",
    "user": "postgres",
    "password": "123"
}


def calculate_price(product_id, base_price):
    """Возвращает цену со скидкой 25%, если за последний месяц не было заказов."""
    conn = None
    try:
        conn = psycopg.connect(**DB_CONFIG)
        cursor = conn.cursor()
        cursor.execute(
            "SELECT COUNT(*) FROM order_items oi "
            "JOIN orders o ON oi.order_id = o.order_id "
            "WHERE oi.product_id = %s "
            "AND o.order_date >= CURRENT_DATE - INTERVAL '1 month'",
            (product_id,)
        )
        result = cursor.fetchone()
        cursor.close()
        orders_count = result[0] if result else 0
        if orders_count == 0:
            return float(base_price) * 0.75
        return float(base_price)
    except PsycopgError as e:
        print(f"Ошибка БД в calculate_price: {e}")
        return float(base_price)
    finally:
        if conn is not None:
            conn.close()


def calculate_prices(product_ids, base_prices, db):
    product_ids = list(product_ids)
    if not product_ids:
        return {}

    # По умолчанию — базовая цена (если ошибка БД или нет заказов)
    result = {pid: float(base_prices.get(pid, 0)) for pid in product_ids}

    conn = db.get_connection()
    if conn is None:
        return result

    try:
        cursor = conn.cursor()
        cursor.execute(
            "SELECT oi.product_id, COUNT(*) "
            "FROM order_items oi "
            "JOIN orders o ON oi.order_id = o.order_id "
            "WHERE oi.product_id = ANY(%s) "
            "AND o.order_date >= CURRENT_DATE - INTERVAL '1 month' "
            "GROUP BY oi.product_id",
            (product_ids,)
        )
        counts = {row[0]: row[1] for row in cursor.fetchall()}
        cursor.close()

        for pid in product_ids:
            base = float(base_prices.get(pid, 0))
            if counts.get(pid, 0) == 0:
                result[pid] = base * 0.75
            else:
                result[pid] = base
    except PsycopgError as e:
        print(f"Ошибка БД в calculate_prices: {e}")
    finally:
        db.release_connection(conn)

    return result