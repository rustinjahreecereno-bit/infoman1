# INFOMAN1 - Week 14

## ToolShare CRUD and Atomic Borrowing Workflow

## 1. Project Continuation

This project continues the ToolShare database and application developed in Week 13.

The application repository is:

https://github.com/rustinjahreecereno-bit/webdev2/tree/week14

The working application is located at:

`C:\Users\RUSTIN JAHREE CERENO\OneDrive\Documents\webdev2`

The application uses the `week14` branch. The Infoman repository contains this week's documentation, SQL scenarios, and evidence only.

The domain remains ToolShare. It manages members, tools, storage locations, certifications, certification requirements, and borrowing records.

## 2. Business Invariant

The borrowing invariant is:

> A tool marked unavailable must have exactly one active borrowing record, and a tool marked available must not have an active borrowing record.

An active borrowing record is identified by `return_date IS NULL`.

The application maintains this invariant by changing the borrowing table and the tool availability state inside one transaction.

## 3. CRUD Resources

The two principal resources are:

1. Tools
2. Borrowings

Tools support:

- Create
- List
- Detail read
- Update
- Delete

Borrowings support:

- Create borrowing
- List borrowing records
- Detail read
- Return borrowing

The browser forms persist data through the Spring Boot REST API and reload the updated data after successful operations.

## 4. Validation and Delete Policy

The application validates required fields in both the browser and backend.

The database remains the final integrity guardrail through:

- Primary keys
- Foreign keys
- Not-null constraints
- Date constraints
- Unique tool/location rules

A tool cannot be deleted when it is referenced by borrowing records or certification requirements. The application returns a clear `409 Conflict` response instead of deleting historical data.

Missing records return `404 Not Found`.

Invalid fields return `400 Bad Request`.

Unavailable tools and already-returned borrowing records return `409 Conflict`.

## 5. Transaction Boundary

The borrowing service uses a public Spring service method annotated with `@Transactional`.

For borrowing creation, the transaction includes:

1. Member lookup
2. Pessimistic tool-row lock
3. Availability checks
4. Borrowing insert
5. Tool availability update
6. Commit after both writes succeed

For returning a tool, the transaction includes:

1. Borrowing-row lock
2. Active-state validation
3. Tool-row lock
4. Return-date update
5. Tool availability update
6. Commit after both writes succeed

The related repository operations remain inside the same service transaction.

The application does not catch and suppress the deliberate runtime failure used in the rollback test. The uncaught runtime exception causes Spring to roll back the transaction.

## 6. ACID Analysis

### Atomicity

The borrowing record and tool availability update commit together or roll back together.

### Consistency

The application preserves the invariant that active borrowings and tool availability agree.

### Isolation

Pessimistic write locks prevent two concurrent requests from borrowing the same available tool.

### Durability

After a successful commit, the borrowing and availability changes remain stored in MySQL.

## 7. Concurrency Risk

A normal read followed by an unconditional update could allow two users to borrow the same last available tool.

The application controls this risk by locking the tool row with a pessimistic write lock:

`@Lock(LockModeType.PESSIMISTIC_WRITE)`

The lock is held until the transaction commits or rolls back. The transaction is short and does not wait for user input.

## 8. Full Rollback and Savepoint Rollback

A full rollback cancels every change made in the current transaction.

A savepoint rollback cancels only changes made after the savepoint. Earlier changes remain visible inside the transaction until a final commit or full rollback.

The SQL script in `transactions.sql` demonstrates:

- Successful commit of two related changes
- Controlled failure after the first write
- Full rollback with no partial persistence
- Savepoint rollback that preserves an earlier mutation
- Final full rollback that removes all transaction changes

## 9. Application Evidence

The application rollback test is:

`BorrowingTransactionRollbackTest`

Verified result:

`Tests run: 1, Failures: 0, Errors: 0, Skipped: 0`

The test deliberately fails after attempting both related database changes. After rollback, the tool remains available and no active borrowing remains from the failed transaction.

## 10. Conclusion

The Week 14 implementation demonstrates persisted browser CRUD, validation, deliberate deletion rules, an atomic multi-record business workflow, concurrency control, full rollback, and savepoint behavior.