-- ToolShare final release schema, revision 1.
-- Select/create the target database separately. This file does not drop objects
-- and does not create or switch databases.

CREATE TABLE storage_location (
    location_code VARCHAR(10) NOT NULL,
    description VARCHAR(100) NOT NULL,
    PRIMARY KEY (location_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE member (
    member_id INT NOT NULL,
    member_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NULL,
    join_date DATE NOT NULL,
    PRIMARY KEY (member_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE certification (
    cert_id INT NOT NULL,
    cert_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (cert_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE tool (
    tool_id INT NOT NULL AUTO_INCREMENT,
    tool_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    purchase_date DATE NOT NULL,
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    location_code VARCHAR(10) NOT NULL,
    PRIMARY KEY (tool_id),
    KEY idx_tool_location (location_code),
    CONSTRAINT fk_tool_location
        FOREIGN KEY (location_code)
        REFERENCES storage_location (location_code)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE borrowing (
    borrow_id INT NOT NULL AUTO_INCREMENT,
    borrow_date DATE NOT NULL,
    return_date DATE NULL,
    member_id INT NOT NULL,
    tool_id INT NOT NULL,
    PRIMARY KEY (borrow_id),
    KEY idx_borrowing_member (member_id),
    KEY idx_borrowing_tool (tool_id),
    CONSTRAINT fk_borrowing_member
        FOREIGN KEY (member_id)
        REFERENCES member (member_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_borrowing_tool
        FOREIGN KEY (tool_id)
        REFERENCES tool (tool_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_borrowing_dates
        CHECK (return_date IS NULL OR return_date >= borrow_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE member_certification (
    member_id INT NOT NULL,
    cert_id INT NOT NULL,
    completion_date DATE NOT NULL,
    PRIMARY KEY (member_id, cert_id),
    KEY idx_member_certification_cert (cert_id),
    CONSTRAINT fk_member_cert_member
        FOREIGN KEY (member_id)
        REFERENCES member (member_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_member_cert_certification
        FOREIGN KEY (cert_id)
        REFERENCES certification (cert_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE tool_requirement (
    tool_id INT NOT NULL,
    cert_id INT NOT NULL,
    PRIMARY KEY (tool_id, cert_id),
    KEY idx_tool_requirement_cert (cert_id),
    CONSTRAINT fk_tool_requirement_tool
        FOREIGN KEY (tool_id)
        REFERENCES tool (tool_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT fk_tool_requirement_certification
        FOREIGN KEY (cert_id)
        REFERENCES certification (cert_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE app_user (
    user_id INT NOT NULL AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL,
    password_hash VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL,
    enabled BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (user_id),
    UNIQUE KEY uq_app_user_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
