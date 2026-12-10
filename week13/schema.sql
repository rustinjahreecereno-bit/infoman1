-- INFOMAN1 WEEK 13
-- ToolShare Database Schema
-- Separate database: toolshare_week13

CREATE DATABASE IF NOT EXISTS toolshare_week13
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE toolshare_week13;

-- 1. STORAGE LOCATION
CREATE TABLE IF NOT EXISTS storage_location (
    location_code VARCHAR(10) NOT NULL,
    description VARCHAR(100) NOT NULL,

    PRIMARY KEY (location_code),

    CONSTRAINT chk_location_description
        CHECK (CHAR_LENGTH(TRIM(description)) > 0)
) ENGINE=InnoDB;

-- 2. MEMBER
CREATE TABLE IF NOT EXISTS member (
    member_id INT NOT NULL,
    member_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NULL,
    join_date DATE NOT NULL,

    PRIMARY KEY (member_id),
    UNIQUE KEY uq_member_phone (phone),

    CONSTRAINT chk_member_name
        CHECK (CHAR_LENGTH(TRIM(member_name)) > 0),

    CONSTRAINT chk_member_phone
        CHECK (
            phone IS NULL OR
            CHAR_LENGTH(TRIM(phone)) BETWEEN 7 AND 20
        )
) ENGINE=InnoDB;

-- 3. CERTIFICATION
CREATE TABLE IF NOT EXISTS certification (
    cert_id INT NOT NULL,
    cert_name VARCHAR(100) NOT NULL,

    PRIMARY KEY (cert_id),
    UNIQUE KEY uq_certification_name (cert_name),

    CONSTRAINT chk_certification_name
        CHECK (CHAR_LENGTH(TRIM(cert_name)) > 0)
) ENGINE=InnoDB;

-- 4. TOOL
CREATE TABLE IF NOT EXISTS tool (
    tool_id INT NOT NULL AUTO_INCREMENT,
    tool_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    purchase_date DATE NOT NULL,
    location_code VARCHAR(10) NOT NULL,

    PRIMARY KEY (tool_id),
    KEY idx_tool_location (location_code),

    CONSTRAINT chk_tool_name
        CHECK (CHAR_LENGTH(TRIM(tool_name)) > 0),

    CONSTRAINT chk_tool_category
        CHECK (CHAR_LENGTH(TRIM(category)) > 0),

    CONSTRAINT fk_tool_location
        FOREIGN KEY (location_code)
        REFERENCES storage_location(location_code)
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5. BORROWING
CREATE TABLE IF NOT EXISTS borrowing (
    borrow_id INT NOT NULL,
    member_id INT NOT NULL,
    tool_id INT NOT NULL,
    borrow_date DATE NOT NULL,
    return_date DATE NULL,

    PRIMARY KEY (borrow_id),
    KEY idx_borrowing_member (member_id),
    KEY idx_borrowing_tool (tool_id),

    CONSTRAINT chk_borrowing_dates
        CHECK (
            return_date IS NULL OR
            return_date >= borrow_date
        ),

    CONSTRAINT fk_borrowing_member
        FOREIGN KEY (member_id)
        REFERENCES member(member_id)
        ON UPDATE CASCADE,

    CONSTRAINT fk_borrowing_tool
        FOREIGN KEY (tool_id)
        REFERENCES tool(tool_id)
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 6. MEMBER CERTIFICATION
CREATE TABLE IF NOT EXISTS member_certification (
    member_id INT NOT NULL,
    cert_id INT NOT NULL,
    completion_date DATE NOT NULL,

    PRIMARY KEY (member_id, cert_id),
    KEY idx_member_certification_cert (cert_id),

    CONSTRAINT fk_member_cert_member
        FOREIGN KEY (member_id)
        REFERENCES member(member_id)
        ON UPDATE CASCADE,

    CONSTRAINT fk_member_cert_certification
        FOREIGN KEY (cert_id)
        REFERENCES certification(cert_id)
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 7. TOOL REQUIREMENT
CREATE TABLE IF NOT EXISTS tool_requirement (
    tool_id INT NOT NULL,
    cert_id INT NOT NULL,

    PRIMARY KEY (tool_id, cert_id),
    KEY idx_tool_requirement_cert (cert_id),

    CONSTRAINT fk_tool_requirement_tool
        FOREIGN KEY (tool_id)
        REFERENCES tool(tool_id)
        ON UPDATE CASCADE,

    CONSTRAINT fk_tool_requirement_certification
        FOREIGN KEY (cert_id)
        REFERENCES certification(cert_id)
        ON UPDATE CASCADE
) ENGINE=InnoDB;