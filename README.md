# 🏦 Bank Management System
### A CLI banking application built with Java + MySQL — where your data actually survives a restart.

---

I got tired of writing Java programs that reset the moment you close the terminal. Arrays forget everything. HashMaps forget everything. So this project was built around one specific goal: make the data *stick*.

This is a fully functional console-based banking system that talks to a real MySQL database. You can register, log in, open an account, deposit money, withdraw it, transfer it to someone else, and check your balance — and none of that disappears when you exit. It uses JDBC to bridge Java and MySQL, and SQL transactions to make sure a transfer that fails halfway through doesn't silently eat someone's money.

---

## What it can do

- Register a new user (duplicate email check included)
- Log in with email + password
- Open a bank account with an initial deposit and a 4-digit security PIN
- Deposit (credit) money into your account
- Withdraw (debit) money — with an insufficient balance guard
- Transfer money between accounts — atomically, so it either fully works or fully doesn't
- Check your current balance (PIN required)

Every financial action requires your security PIN. The app won't touch your balance without it.

---

## How the code is structured

The project is split into 4 classes, each owning a specific slice of the system:

**`BankingApp.java`** — The entry point. It sets up the database connection, creates the Scanner, and runs the main menu loop. It's the glue that connects everything else together. Nothing smart happens here — it just decides *who* to hand control to.

**`User.java`** — Handles registration and login. On registration, it checks if the email already exists before inserting. On login, it queries the database and returns the email on success or `null` on failure. The calling code in `BankingApp` uses that null-check to decide what to show next.

**`Accounts.java`** — Handles account creation. It auto-generates account numbers by pulling the highest existing one from the database and incrementing it (starting from `10000100` if the table is empty). It also exposes `account_exist()` and `getAccount_number()` for the main app to use.

**`AccountManager.java`** — The core of the app. Credit, debit, transfer, and balance inquiry all live here. The transfer method is the most interesting — it uses `connection.setAutoCommit(false)` to open a transaction, fires the debit and credit updates separately, and only calls `commit()` if both succeed. If either fails, it calls `rollback()`. That's what makes it safe.

---

## Database schema

The included `banksql.sql` file sets everything up. Run it once and you're good.

```sql
CREATE TABLE user (
    full_name VARCHAR(255) NOT NULL,
    email     VARCHAR(255) PRIMARY KEY,
    password  VARCHAR(255) NOT NULL
);

CREATE TABLE accounts (
    account_number BIGINT        PRIMARY KEY,
    full_name      VARCHAR(255)  NOT NULL,
    email          VARCHAR(255)  NOT NULL UNIQUE,
    balance        DECIMAL(10,2) NOT NULL,
    security_pin   CHAR(4)       NOT NULL
);
```

The `email` column in `accounts` links a bank account back to its user. One user, one account — enforced by the `UNIQUE` constraint on email.

---

## Setup & Running

**Prerequisites:** Java (JDK 8+), MySQL, and the MySQL Connector/J JAR.

**1. Set up the database**
```sql
CREATE DATABASE bankingdb;
USE bankingdb;
-- then run banksql.sql
source banksql.sql;
```

**2. Update the connection details in `BankingApp.java`**
```java
private static final String url      = "jdbc:mysql://localhost:3306/bankingdb";
private static final String username = "root";
private static final String password = "your_password_here";
```

**3. Compile** (make sure the MySQL connector JAR is on your classpath)
```bash
javac -cp .;mysql-connector-j-x.x.x.jar *.java
```

**4. Run**
```bash
java -cp .;mysql-connector-j-x.x.x.jar BankingApp
```

> On Mac/Linux, replace `;` with `:` in the classpath.

---

## Known limitations

This is a learning project, so it's worth being upfront about what it doesn't do:

- **Passwords and PINs are stored as plain text.** A production system would hash these with BCrypt before storing.
- **One account per user.** The schema enforces this with a UNIQUE constraint on email in the accounts table.
- **No transaction history.** Transfers and debits aren't logged anywhere — once the balance updates, there's no record of what happened.
- **DB credentials are hardcoded.** Should be moved to a `.env` file or config properties in a real setup.

These are the natural next steps if the project were to grow.

---

## Tech used

- Java (no frameworks — pure JDBC)
- MySQL 8
- MySQL Connector/J driver (`com.mysql.cj.jdbc.Driver`)

---

## Why I built this

Most beginner Java projects stop at the "in-memory" stage — you write a banking system with a `HashMap` and it works until you press stop. The actual interesting problem is making data survive. JDBC felt like the right bridge to cross that gap, and SQL transactions were the part that made the transfer logic feel real rather than just simulated. That's what this project is really about.
