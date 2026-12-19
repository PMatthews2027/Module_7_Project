#Paullenne Matthews
#12-19-2026
#CSC6302

"""
Business Logic Layer for CSC6302 Programming Project 7.

This module validates application input and coordinates the required workflows.
Database operations are delegated to the Data Access Layer; this file does not
execute SQL or connect directly to MySQL.
"""

from src.data_access.database import Database


class GiftService:
    """Application rules for gift searches, wish lists, eligibility, and packing."""

    def __init__(self, database=None):
        # Dependency injection allows the service to be tested with a mock DAL.
        self.db = database if database is not None else Database()

    @staticmethod
    def _positive_id(person_id):
        try:
            value = int(person_id)
        except (TypeError, ValueError) as exc:
            raise ValueError("Person ID must be a positive integer.") from exc

        if value <= 0:
            raise ValueError("Person ID must be a positive integer.")
        return value

    @staticmethod
    def _clean_text(value, field_name, max_length):
        if value is None:
            raise ValueError(f"{field_name} is required.")

        cleaned = str(value).strip()
        if not cleaned:
            raise ValueError(f"{field_name} is required.")
        if len(cleaned) > max_length:
            raise ValueError(
                f"{field_name} cannot exceed {max_length} characters."
            )
        return cleaned

    @staticmethod
    def _age(value, field_name="Age"):
        # Reject booleans and fractional values instead of silently converting.
        if isinstance(value, bool):
            raise ValueError(f"{field_name} must be a non-negative whole number.")

        try:
            converted = int(value)
        except (TypeError, ValueError) as exc:
            raise ValueError(
                f"{field_name} must be a non-negative whole number."
            ) from exc

        if str(value).strip() != str(converted) and not isinstance(value, int):
            raise ValueError(f"{field_name} must be a whole number.")
        if converted < 0:
            raise ValueError(f"{field_name} cannot be negative.")
        return converted

    @staticmethod
    def _first_result_row(result):
        """Unwrap the first row from the DAL's stored-procedure result sets."""
        if not result:
            return None
        first_set = result[0]
        if not first_set:
            return None
        return first_set[0]

    def find_gifts(self, category, recipient_age):
        """Return gifts in a category that are appropriate for the recipient."""
        category = self._clean_text(category, "Category", 100)
        age = self._age(recipient_age, "Recipient age")
        return self.db.gifts_by_category_age(category, age)

    def create_wishlist(self, person_id, gifts):
        """
        Create a wish list and ask the DAL to call sp_create_wishlist.

        Each gift must be a dictionary containing gift_name, brand_name,
        recommended_age, and category_name. The stored procedure handles
        insertion/reuse of database records and delivery assignment rules.
        """
        person_id = self._positive_id(person_id)

        if not isinstance(gifts, (list, tuple)) or not gifts:
            raise ValueError("A wish list must contain at least one gift.")

        cleaned_gifts = []
        required_fields = {
            "gift_name": ("Gift name", 200),
            "brand_name": ("Brand name", 150),
            "category_name": ("Category name", 100),
        }

        for position, gift in enumerate(gifts, start=1):
            if not isinstance(gift, dict):
                raise ValueError(f"Gift {position} must be a dictionary.")

            cleaned = {}
            for key, (label, max_length) in required_fields.items():
                cleaned[key] = self._clean_text(
                    gift.get(key), f"{label} for gift {position}", max_length
                )

            if "recommended_age" not in gift:
                raise ValueError(
                    f"Recommended age is required for gift {position}."
                )

            cleaned["recommended_age"] = self._age(
                gift["recommended_age"],
                f"Recommended age for gift {position}",
            )
            cleaned_gifts.append(cleaned)

        result = self.db.create_wishlist(person_id, cleaned_gifts)
        row = self._first_result_row(result)

        # Return a compact application-level value rather than exposing cursor data.
        if isinstance(row, dict) and "wishlist_id" in row:
            return {"wishlist_id": row["wishlist_id"]}
        return {"result": "Wishlist procedure completed", "raw_result": result}

    def change_eligibility(self, person_id, eligible):
        """
        Change a person's nice/naughty status.

        Accepts True/False or common text equivalents from a console interface.
        """
        person_id = self._positive_id(person_id)

        if isinstance(eligible, str):
            normalized = eligible.strip().lower()
            if normalized in {"true", "yes", "y", "eligible", "nice"}:
                eligible_value = True
            elif normalized in {"false", "no", "n", "ineligible", "naughty"}:
                eligible_value = False
            else:
                raise ValueError(
                    "Eligibility must be yes/no, true/false, nice/naughty."
                )
        elif isinstance(eligible, bool):
            eligible_value = eligible
        else:
            raise ValueError("Eligibility must be a Boolean or a yes/no value.")

        result = self.db.set_eligibility(person_id, eligible_value)
        row = self._first_result_row(result)

        if isinstance(row, dict):
            return {
                "person_id": row.get("id", person_id),
                "person_name": row.get("person_name"),
                "is_eligible": row.get("is_eligible", eligible_value),
            }
        return {"person_id": person_id, "is_eligible": eligible_value}

    def get_packing_list(self, continent):
        """Return the delivery packing list for the requested continent."""
        continent = self._clean_text(continent, "Continent", 100)
        return self.db.packing_list(continent)
