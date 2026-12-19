#Paullenne Matthews
#12-19-2026
#CSC6302

"""
Data Access Layer for CSC6302 Programming Project 7.

All application database reads and writes are performed through the four
stored procedures required by the assignment. The DAL returns ordinary Python
lists and dictionaries instead of exposing cursor objects or raw fetch results.

Expected environment variables:
    DB_HOST=localhost
    DB_PORT=3306
    DB_USER=your_mysql_user
    DB_PASSWORD=your_mysql_password
    DB_NAME=santa_gift_delivery

An optional .env file is loaded when python-dotenv is installed.
"""

import os
from typing import Any, Dict, List, Optional

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    # Environment variables can also be supplied by the operating system.
    pass

try:
    import mysql.connector
    from mysql.connector import Error
except ImportError as exc:
    raise ImportError(
        "MySQL Connector/Python is required. Install it with: "
        "pip install mysql-connector-python"
    ) from exc


class Database:
    """Connect to MySQL and execute the project's stored procedures."""

    def __init__(
        self,
        host: Optional[str] = None,
        port: Optional[int] = None,
        user: Optional[str] = None,
        password: Optional[str] = None,
        database: Optional[str] = None,
        connection_timeout: int = 10,
    ):
        self.config = {
            "host": host or os.getenv("DB_HOST", "localhost"),
            "port": int(port or os.getenv("DB_PORT", "3306")),
            "user": user or os.getenv("DB_USER"),
            "password": password if password is not None else os.getenv("DB_PASSWORD"),
            "database": database or os.getenv("DB_NAME", "santa_gift_delivery"),
            "connection_timeout": connection_timeout,
        }

        if not self.config["user"]:
            raise ValueError(
                "MySQL username is missing. Set DB_USER in your .env file "
                "or pass user= when creating Database."
            )

    def _connect(self):
        """Create a new connection for one operation."""
        try:
            return mysql.connector.connect(**self.config)
        except Error as exc:
            raise ConnectionError(
                f"Could not connect to MySQL database "
                f"'{self.config['database']}': {exc}"
            ) from exc

    @staticmethod
    def _rows_to_dicts(cursor) -> List[Dict[str, Any]]:
        """Convert the current result set into plain dictionaries."""
        columns = list(cursor.column_names or [])
        rows = cursor.fetchall()
        return [dict(zip(columns, row)) for row in rows]

    def _call_procedure(self, procedure_name: str, parameters=()):
        """
        Execute a stored procedure and return its result sets as plain data.

        Return shape: [ [ {column: value, ...}, ... ], ... ]
        Each inner list represents one result set. No cursor or connection
        object is returned to the business layer.
        """
        connection = None
        cursor = None
        result_sets = []

        try:
            connection = self._connect()
            cursor = connection.cursor()
            cursor.callproc(procedure_name, parameters)

            for result_cursor in cursor.stored_results():
                try:
                    result_sets.append(self._rows_to_dicts(result_cursor))
                finally:
                    result_cursor.close()

            # Stored procedures own their transaction boundaries where needed.
            # This commit also safely closes out any connector-side transaction.
            connection.commit()
            return result_sets

        except Error as exc:
            if connection is not None and connection.is_connected():
                connection.rollback()
            raise RuntimeError(
                f"Database operation '{procedure_name}' failed: {exc}"
            ) from exc

        finally:
            if cursor is not None:
                cursor.close()
            if connection is not None and connection.is_connected():
                connection.close()

    def gifts_by_category_age(self, category: str, age: int):
        """Call sp_get_gifts_by_category_age."""
        return self._call_procedure(
            "sp_get_gifts_by_category_age",
            (category, age),
        )

    def create_wishlist(self, person_id: int, gifts: list):
        """
        Call sp_create_wishlist.

        MySQL's JSON parameter is supplied as a JSON string. Each gift should
        contain gift_name, brand_name, recommended_age, and category_name.
        """
        import json

        gifts_json = json.dumps(gifts, ensure_ascii=False)
        return self._call_procedure(
            "sp_create_wishlist",
            (person_id, gifts_json),
        )

    def packing_list(self, continent: str):
        """Call sp_get_gifts_by_continent."""
        return self._call_procedure(
            "sp_get_gifts_by_continent",
            (continent,),
        )

    def set_eligibility(self, person_id: int, is_eligible: bool):
        """Call sp_set_eligibility."""
        return self._call_procedure(
            "sp_set_eligibility",
            (person_id, is_eligible),
        )

    def test_connection(self):
        """Return True when MySQL can be reached; otherwise raise an error."""
        connection = self._connect()
        try:
            return connection.is_connected()
        finally:
            if connection.is_connected():
                connection.close()
