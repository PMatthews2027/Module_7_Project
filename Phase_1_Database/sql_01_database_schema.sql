-- Paullenne Matthews
-- CSC6302 Programming Project 7
-- Phase One: Initial database schema
-- 12-18-2026

CREATE DATABASE IF NOT EXISTS santa_gift_delivery;
USE santa_gift_delivery;

-- 1. Continents contain many cities.
CREATE TABLE Continent (
    id INT AUTO_INCREMENT PRIMARY KEY,
    continent_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 2. Each city belongs to one continent.
CREATE TABLE City (
    id INT AUTO_INCREMENT PRIMARY KEY,
    city_name VARCHAR(150) NOT NULL,
    continent_id INT NOT NULL,
    CONSTRAINT fk_city_continent
        FOREIGN KEY (continent_id) REFERENCES Continent(id)
) ENGINE=InnoDB;

-- 3. Brands are separated from gifts to avoid repeating brand data.
CREATE TABLE Brand (
    id INT AUTO_INCREMENT PRIMARY KEY,
    brand_name VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

-- 4. Categories are separated from gifts to avoid repeating category data.
CREATE TABLE Category (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

-- 5. Gift has an id primary key as required by the assignment.
-- Do not add a UNIQUE constraint to gift_name during initial testing.
CREATE TABLE Gift (
    id INT AUTO_INCREMENT PRIMARY KEY,
    gift_name VARCHAR(200) NOT NULL,
    brand_id INT NOT NULL,
    recommended_age INT NOT NULL,
    category_id INT NOT NULL,
    CONSTRAINT fk_gift_brand
        FOREIGN KEY (brand_id) REFERENCES Brand(id),
    CONSTRAINT fk_gift_category
        FOREIGN KEY (category_id) REFERENCES Category(id),
    CONSTRAINT chk_gift_recommended_age CHECK (recommended_age >= 0)
) ENGINE=InnoDB;

-- 6. A person is eligible or ineligible to receive gifts.
-- An ineligible recipient can be assigned coal by the application logic.
CREATE TABLE Person (
    id INT AUTO_INCREMENT PRIMARY KEY,
    person_name VARCHAR(150) NOT NULL,
    street_address VARCHAR(255) NOT NULL,
    age INT NOT NULL,
    city_id INT NOT NULL,
    is_eligible BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_person_city
        FOREIGN KEY (city_id) REFERENCES City(id),
    CONSTRAINT chk_person_age CHECK (age >= 0)
) ENGINE=InnoDB;

-- 7. A person may create a wish list. No UNIQUE constraint is imposed on
-- person_id, so the schema does not prohibit multiple lists per person.
CREATE TABLE Wishlist (
    id INT AUTO_INCREMENT PRIMARY KEY,
    person_id INT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_wishlist_person
        FOREIGN KEY (person_id) REFERENCES Person(id)
) ENGINE=InnoDB;

-- 8. Wishlist_Item resolves the many-to-many relationship between Wishlist
-- and Gift: a wish list can contain many gifts, and a gift can appear on
-- many wish lists.
CREATE TABLE Wishlist_Item (
    id INT AUTO_INCREMENT PRIMARY KEY,
    wishlist_id INT NOT NULL,
    gift_id INT NOT NULL,
    CONSTRAINT fk_wishlist_item_wishlist
        FOREIGN KEY (wishlist_id) REFERENCES Wishlist(id),
    CONSTRAINT fk_wishlist_item_gift
        FOREIGN KEY (gift_id) REFERENCES Gift(id)
) ENGINE=InnoDB;

-- 9. Gift_Delivery records the gift assigned for delivery to a person.
-- The application/stored procedures will enforce the assignment rules:
-- eligible recipients receive up to three age-appropriate requested gifts;
-- ineligible recipients receive coal only.
CREATE TABLE Gift_Delivery (
    id INT AUTO_INCREMENT PRIMARY KEY,
    person_id INT NOT NULL,
    gift_id INT NOT NULL,
    delivery_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_gift_delivery_person
        FOREIGN KEY (person_id) REFERENCES Person(id),
    CONSTRAINT fk_gift_delivery_gift
        FOREIGN KEY (gift_id) REFERENCES Gift(id)
) ENGINE=InnoDB;

-- Initial schema complete.
-- Add sample records only after reviewing/importing the database design.
