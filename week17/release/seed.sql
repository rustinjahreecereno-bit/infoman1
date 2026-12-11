-- Fictional ToolShare Week 17 demonstration data.
-- No login credentials or password hashes are seeded. Provision local users
-- with the application's provision-users profile after database installation.

INSERT INTO storage_location (location_code, description) VALUES
    ('LAB-A', 'Workshop cabinet A'),
    ('LAB-B', 'Workshop shelf B'),
    ('LAB-C', 'Workshop locker C');

INSERT INTO member (member_id, member_name, phone, join_date) VALUES
    (1701, 'Alex Rivera', '09000001701', '2026-10-01'),
    (1702, 'Jamie Santos', '09000001702', '2026-10-02'),
    (1703, 'Casey Dela Cruz', '09000001703', '2026-10-03');

INSERT INTO certification (cert_id, cert_name) VALUES
    (1701, 'Workshop Safety'),
    (1702, 'Power Tool Basics');

INSERT INTO tool (
    tool_id, tool_name, category, purchase_date, is_available, location_code
) VALUES
    (1701, 'Cordless Drill', 'Power Tools', '2026-09-10', TRUE, 'LAB-A'),
    (1702, 'Hand Saw', 'Hand Tools', '2026-09-12', TRUE, 'LAB-B'),
    (1703, 'Safety Goggles Set', 'Safety Equipment', '2026-09-15', TRUE, 'LAB-C');

INSERT INTO borrowing (borrow_id, borrow_date, return_date, member_id, tool_id)
VALUES (1701, '2026-10-05', '2026-10-06', 1701, 1702);

INSERT INTO member_certification (member_id, cert_id, completion_date)
VALUES (1701, 1701, '2026-09-20');

INSERT INTO tool_requirement (tool_id, cert_id)
VALUES (1701, 1702);
