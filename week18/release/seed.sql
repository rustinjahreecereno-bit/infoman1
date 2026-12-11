-- Fictional ToolShare final-exam fixtures.
-- No passwords, password hashes, or user accounts are seeded.

INSERT INTO storage_location (location_code, description) VALUES
    ('LAB-A', 'Workshop cabinet A'),
    ('LAB-B', 'Workshop shelf B'),
    ('LAB-C', 'Workshop locker C');

INSERT INTO member (member_id, member_name, phone, join_date) VALUES
    (1801, 'Alex Rivera', '09000001801', '2026-10-01'),
    (1802, 'Jamie Santos', '09000001802', '2026-10-02'),
    (1803, 'Casey Dela Cruz', '09000001803', '2026-10-03');

INSERT INTO certification (cert_id, cert_name) VALUES
    (1801, 'Workshop Safety'),
    (1802, 'Power Tool Basics');

INSERT INTO tool (
    tool_id, tool_name, category, purchase_date, is_available, location_code
) VALUES
    (1801, 'Cordless Drill', 'Power Tools', '2026-09-10', TRUE, 'LAB-A'),
    (1802, 'Hand Saw', 'Hand Tools', '2026-09-12', TRUE, 'LAB-B'),
    (1803, 'Safety Goggles Set', 'Safety Equipment', '2026-09-15', TRUE, 'LAB-C');

INSERT INTO borrowing (borrow_id, borrow_date, return_date, member_id, tool_id)
VALUES (1801, '2026-10-05', '2026-10-06', 1801, 1802);

INSERT INTO member_certification (member_id, cert_id, completion_date)
VALUES (1801, 1801, '2026-09-20');

INSERT INTO tool_requirement (tool_id, cert_id)
VALUES (1801, 1802);
