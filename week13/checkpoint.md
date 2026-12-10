\# INFOMAN1 Week 13 - Checkpoint

\## ToolShare Database Implementation and Verification



\### Project Information



\- Project: ToolShare

\- Database: toolshare\_week13

\- Database Server: MySQL Community Server 26.7.0

\- Storage Engine: InnoDB

\- Application: ToolShare Spring Boot Web Application

\- Repository: INFOMAN1



\---



\## 1. Baseline Database Audit



\*\*Requirement:\*\* Review the existing database structure and identify

its tables, relationships, and possible improvements.



\*\*Completed:\*\*

\- Inspected the original ToolShare DDL.

\- Identified seven related tables.

\- Reviewed primary keys, foreign keys, and composite keys.

\- Identified missing unique and check constraints.

\- Created a separate Week 13 database to preserve the original.



\*\*Result:\*\* PASS



\---



\## 2. Schema Design and Normalization



\*\*Requirement:\*\* Implement a relational database schema with

appropriate keys, relationships, and integrity constraints.



\*\*Completed:\*\*

\- Created seven related tables.

\- Implemented seven primary keys.

\- Implemented seven foreign keys.

\- Added two unique constraints.

\- Added seven check constraints.

\- Used composite primary keys in the junction tables.

\- Applied InnoDB for referential integrity.

\- Implemented AUTO\_INCREMENT for tool\_id.



\*\*Result:\*\* PASS



\*\*Evidence:\*\*

\- schema.sql

\- constraints\_metadata.png



\---



\## 3. Sample Data Implementation



\*\*Requirement:\*\* Populate the database with consistent

and related sample records.



\*\*Completed:\*\*



| Table | Expected Records | Actual Records |

|---|---:|---:|

| storage\_location | 3 | 3 |

| member | 6 | 6 |

| certification | 4 | 4 |

| tool | 8 | 8 |

| borrowing | 6 | 6 |

| member\_certification | 4 | 4 |

| tool\_requirement | 4 | 4 |

| \*\*Total\*\* | \*\*35\*\* | \*\*35\*\* |



\*\*Result:\*\* PASS



\*\*Evidence:\*\*

\- seed.sql

\- Verified SQL record-count output



\---



\## 4. Database Views and Live Updates



\*\*Requirement:\*\* Create useful database views using related

tables and demonstrate how views reflect changes to their

underlying tables.



\*\*Completed:\*\*



| View | Purpose | Verified Rows |

|---|---|---:|

| vw\_tool\_inventory | Tool and storage location details | 8 |

| vw\_borrowing\_details | Member and borrowing details | 6 |

| vw\_tool\_certifications | Tool certification requirements | 4 |

| vw\_member\_certifications | Member certification records | 4 |



The live update test changed a storage location description.

The updated value appeared in vw\_tool\_inventory.



The transaction was rolled back and the original description

was restored.



\*\*Result:\*\* PASS



\*\*Evidence:\*\*

\- views.sql

\- views\_results.png

\- view\_live\_update.png



\---



\## 5. Database Integrity Testing



\*\*Requirement:\*\* Demonstrate that database constraints

reject invalid data.



| Test | Expected Result | Actual Result |

|---|---|---|

| Duplicate member phone | Error 1062 | Rejected |

| Invalid member foreign key | Error 1452 | Rejected |

| Return date before borrow date | Error 3819 | Rejected |



A separate count query confirmed that the attempted test

records were not inserted.



\*\*Result:\*\* PASS



\*\*Evidence:\*\*

\- unique\_rejection.png

\- foreign\_key\_rejection.png

\- check\_rejection.png

\- constraints\_metadata.png



\---



\## 6. Application and Database Integration



\*\*Requirement:\*\* Trace an application read from the

interface to the database and back to the user.



\*\*Completed:\*\*



1\. Opened the ToolShare dashboard.

2\. The frontend requested the tool inventory through

&#x20;  the `/api/tools` endpoint.

3\. The Spring Boot backend connected to MySQL.

4\. Hibernate used the `toolshare\_week13` database.

5\. The API returned eight tool records.

6\. The dashboard displayed the retrieved tool inventory.



\*\*Verified database connection:\*\*



`jdbc:mysql://localhost:3306/toolshare\_week13`



\*\*API endpoint tested:\*\*



`GET /api/tools?page=0\&size=20`



\*\*Observed API results:\*\*

\- Total elements: 8

\- Total pages: 1

\- Page number: 0



Database credentials were provided through the

DB\_PASSWORD environment variable rather than being

hardcoded into the repository.



\*\*Result:\*\* PASS



\*\*Evidence:\*\*

\- application\_database\_read.png



\---



\## Final Checkpoint Summary



| Requirement | Status |

|---|---|

| Baseline database audit | PASS |

| Schema and normalization | PASS |

| Sample data implementation | PASS |

| Database views and live updates | PASS |

| Database integrity testing | PASS |

| Application integration | PASS |



\### Files Included



\- lecture.md

\- checkpoint.md

\- schema.sql

\- seed.sql

\- views.sql

\- evidence/



\### Overall Status



The Week 13 ToolShare database was created, populated,

tested, and connected successfully to the existing

ToolShare application.



All six checkpoint areas have been demonstrated using

the recorded SQL results and evidence screenshots.
