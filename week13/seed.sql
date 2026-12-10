-- INFOMAN1 WEEK 13
-- ToolShare Sample Data
-- Database: toolshare_week13
-- Fictional and deterministic sample records
-- Safe to rerun: clears and reloads only this database's records

USE toolshare_week13;

START TRANSACTION;

-- Clear existing data in child-first order
DELETE FROM borrowing;
DELETE FROM member_certification;
DELETE FROM tool_requirement;
DELETE FROM tool;
DELETE FROM certification;
DELETE FROM member;
DELETE FROM storage_location;

-- 1. STORAGE LOCATIONS (3 records)
INSERT INTO storage_location (location_code, description) VALUES
('A3', 'Shelf A3 - Power Tools'),
('B1', 'Pegboard B1 - Garden Tools'),
('C2', 'Cabinet C2 - General');

-- 2. MEMBERS (6 records)
INSERT INTO member (member_id, member_name, phone, join_date) VALUES
(1, 'Maria Santos', '09171234567', '2024-03-15'),
(2, 'Jose Rizal',   '09179876543', '2025-02-10'),
(3, 'Ana Reyes',    '09172223333', '2025-06-01'),
(4, 'Mark Cruz',    '09174445555', '2023-11-20'),
(5, 'Liza Gomez',   '09175556666', '2025-01-15'),
(6, 'Kevin Lim',    '09176667777', '2025-08-05');

-- 3. CERTIFICATIONS (4 records)
INSERT INTO certification (cert_id, cert_name) VALUES
(1, 'Chainsaw Safety'),
(2, 'Welding Basics'),
(3, 'Power Tool Handling'),
(4, 'Garden Equipment Use');

-- 4. TOOLS (8 records)
INSERT INTO tool
(tool_id, tool_name, category, purchase_date, location_code)
VALUES
(1, 'Cordless Drill',  'Power Tools', '2023-05-10', 'A3'),
(2, 'Circular Saw',    'Power Tools', '2023-08-22', 'A3'),
(3, 'Angle Grinder',   'Power Tools', '2024-06-15', 'A3'),
(4, 'Garden Shovel',   'Garden',      '2023-12-01', 'B1'),
(5, 'Hedge Trimmer',   'Garden',      '2024-03-20', 'B1'),
(6, 'Hammer Set',      'Hand Tools',  '2024-09-10', 'C2'),
(7, 'Welding Machine', 'Metalwork',   '2024-02-11', 'C2'),
(8, 'Lawn Mower',      'Garden',      '2024-11-05', 'B1');

-- 5. TOOL CERTIFICATION REQUIREMENTS (4 records)
INSERT INTO tool_requirement (tool_id, cert_id) VALUES
(2, 3),
(3, 3),
(7, 2),
(8, 4);

-- 6. MEMBER CERTIFICATION COMPLETIONS (4 records)
INSERT INTO member_certification
(member_id, cert_id, completion_date)
VALUES
(1, 3, '2024-04-01'),
(2, 2, '2025-03-01'),
(3, 4, '2025-06-15'),
(5, 3, '2025-02-01');

-- 7. BORROWING RECORDS (6 records)
INSERT INTO borrowing
(borrow_id, member_id, tool_id, borrow_date, return_date)
VALUES
(1, 1, 1, '2025-09-01', '2025-09-10'),
(2, 1, 2, '2025-09-12', NULL),
(3, 2, 7, '2025-09-05', NULL),
(4, 3, 4, '2025-08-20', '2025-08-28'),
(5, 4, 6, '2025-07-10', '2025-07-15'),
(6, 5, 3, '2025-09-08', '2025-09-14');

COMMIT;