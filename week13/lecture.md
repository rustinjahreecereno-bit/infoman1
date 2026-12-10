\# INFOMAN1 - Week 13

\## ToolShare Database Design, Implementation, and Integration



\### 1. Project Overview



ToolShare is a tool-sharing and borrowing management database.

It stores information about members, tools, storage locations,

certifications, and borrowing transactions.



For Week 13, a separate database named `toolshare\_week13`

was created to implement an improved version of the existing

ToolShare database design.



The implementation uses MySQL Community Server 26.7.0

with the InnoDB storage engine.



\### 2. Learning Objectives



The objectives of this activity are to:



1\. Review an existing relational database design.

2\. Implement a structured schema using primary and foreign keys.

3\. Apply unique and check constraints for data validation.

4\. Populate related tables with consistent sample data.

5\. Create and test database views using SQL joins.

6\. Demonstrate how an application retrieves database records.



\### 3. Baseline Database Audit



The original ToolShare database contained seven related tables:



\- storage\_location

\- member

\- certification

\- tool

\- borrowing

\- member\_certification

\- tool\_requirement



The original design already had primary keys, foreign keys,

and composite primary keys for its junction tables.



However, the original schema did not include the additional

unique and check constraints implemented in Week 13.

The original tool\_id also used a regular integer primary key

without AUTO\_INCREMENT.



Week 13 improved the schema by introducing:



\- Unique member phone numbers.

\- Unique certification names.

\- Check constraints for required text fields.

\- Phone length validation.

\- Borrowing and return date validation.

\- AUTO\_INCREMENT for tool\_id.

\- Explicitly named foreign key constraints.



The original database was preserved. The Week 13

implementation uses a separate database.



\### 4. Database Tables and Relationships



The database consists of seven tables.



\*\*storage\_location\*\*



Stores the location code and description of each tool

storage area.



\*\*member\*\*



Stores member identification, name, phone number,

and registration date.



\*\*certification\*\*



Stores the available certification names and IDs.



\*\*tool\*\*



Stores tool names, categories, purchase dates,

and their assigned storage locations.



\*\*borrowing\*\*



Records which member borrowed a tool, the borrowing date,

and the return date.



\*\*member\_certification\*\*



Connects members to certifications they have completed.

The completion date is also recorded.



\*\*tool\_requirement\*\*



Connects tools to the certifications required to use them.



\### 5. Entity Relationships



The database uses the following relationships:



\- One storage location can contain many tools.

\- One member can have many borrowing records.

\- One tool can appear in many borrowing records.

\- Members and certifications have a many-to-many relationship

&#x20; through member\_certification.

\- Tools and certification requirements have a

&#x20; many-to-many relationship through tool\_requirement.



The member\_certification and tool\_requirement tables

resolve many-to-many relationships using composite

primary keys.



\### 6. Functional Dependencies and Normalization



The principal functional dependencies are:



\- location\_code -> description

\- member\_id -> member\_name, phone, join\_date

\- cert\_id -> cert\_name

\- tool\_id -> tool\_name, category, purchase\_date, location\_code

\- borrow\_id -> member\_id, tool\_id, borrow\_date, return\_date

\- (member\_id, cert\_id) -> completion\_date

\- (tool\_id, cert\_id) -> no additional non-key attributes



The schema follows the main principles of normalization.



\*\*First Normal Form (1NF)\*\*



Each table contains individual values in its columns.

There are no repeating groups or multiple values stored

inside a single field.



\*\*Second Normal Form (2NF)\*\*



The two junction tables use composite primary keys.

The completion\_date in member\_certification depends on

the complete member\_id and cert\_id combination.

The tool\_requirement table has no non-key attribute

that depends on only part of its composite key.



\*\*Third Normal Form (3NF)\*\*



Non-key attributes describe their respective table entities.

Storage descriptions are kept in storage\_location instead

of being repeated in tool records.

Certification names are stored in certification rather

than repeated in the junction tables.



This structure reduces unnecessary duplication

and helps maintain consistency.



\### 7. Database Integrity Constraints



The Week 13 schema implements:



\- 7 primary key constraints.

\- 7 foreign key constraints.

\- 2 unique constraints.

\- 7 check constraints.



Examples of validation rules include:



\*\*Unique member phone\*\*



A phone number cannot be assigned to multiple members.



\*\*Unique certification name\*\*



A certification name cannot be duplicated.



\*\*Borrowing date validation\*\*



A return date must be equal to or later than the

borrowing date. A NULL return date represents an active

borrowing record.



\*\*Foreign key validation\*\*



A borrowing record must reference an existing member

and an existing tool.



The constraints were verified through MySQL metadata

and database insertion tests.



\### 8. Sample Data



The database was populated with fictional sample records.



| Table | Records |

|---|---:|

| storage\_location | 3 |

| member | 6 |

| certification | 4 |

| tool | 8 |

| borrowing | 6 |

| member\_certification | 4 |

| tool\_requirement | 4 |

| \*\*Total\*\* | \*\*35\*\* |



The records were checked using SQL COUNT queries.



\### 9. Database Views



Four views were created.



\*\*vw\_tool\_inventory\*\*



Combines tool information with its storage location.



\*\*vw\_borrowing\_details\*\*



Combines borrowing records with member and tool information.

It also displays whether a borrowing record is Active

or Returned.



\*\*vw\_tool\_certifications\*\*



Shows the certifications associated with each tool.



\*\*vw\_member\_certifications\*\*



Shows members and the certifications they completed,

including completion dates.



All four views were successfully created and tested.



\### 10. View Versus Table



A table stores the actual database records.



A view is a stored SQL query that presents information

from one or more underlying tables.



The live update test demonstrated that changing a

storage\_location description changed the corresponding

value displayed by vw\_tool\_inventory.



The transaction was rolled back afterward, restoring

the original description.



This demonstrated that the view reflects its underlying

table data rather than maintaining a separate copy

of the displayed records.



\### 11. Constraint Testing



Three negative tests were performed.



\*\*Test 1: Duplicate phone number\*\*



An attempt to insert a member using an existing phone

number was rejected with MySQL error 1062.



\*\*Test 2: Invalid foreign key\*\*



An attempt to create a borrowing record referencing

a nonexistent member was rejected with MySQL error 1452.



\*\*Test 3: Invalid borrowing dates\*\*



An attempt to insert a return date earlier than

the borrowing date was rejected with MySQL error 3819.



A subsequent count query confirmed that the failed

test records were not inserted.



\### 12. Application and Database Integration



The existing ToolShare Spring Boot application was

temporarily configured through environment variables

to connect to the Week 13 database.



The application successfully started and connected to:



toolshare\_week13



The API endpoint tested was:



GET /api/tools?page=0\&size=20



The response contained eight tool records and reported

eight total elements and one total page.



The browser dashboard also displayed the tool inventory.



This demonstrates the application read flow:



User opens the ToolShare dashboard

\-> Frontend requests the tool inventory API

\-> Backend retrieves records from MySQL

\-> API returns JSON data

\-> Frontend displays the retrieved tools



The API response and dashboard were verified using

the Week 13 database.



\### 13. Database Credentials and Security



Database credentials should not be written directly

into source code or committed to GitHub.



The Spring Boot configuration uses:



spring.datasource.password=${DB\_PASSWORD}



The DB\_PASSWORD environment variable supplies the

database password at runtime.



For the Week 13 integration test, the password was

entered through a protected prompt and passed to the

application as a temporary environment variable.



This helps prevent database credentials from being

stored in the project repository.



\### 14. Conclusion



The Week 13 ToolShare database was successfully

implemented using seven related tables, primary keys,

foreign keys, unique constraints, and check constraints.



The database was populated with 35 sample records.

Four views were created and tested.



The unique, foreign key, and check constraint tests

successfully rejected invalid records.



The application also successfully retrieved and

displayed all eight tool records from the new

Week 13 database.



The implementation demonstrates relational database

design, normalization, data integrity, database views,

and application-database integration.
