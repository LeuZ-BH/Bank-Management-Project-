-- Must Create a Database before using it for making tables ---

USE bankingdb;


DROP TABLE IF EXISTS accounts;
DROP TABLE IF EXISTS user;


CREATE TABLE user (
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) PRIMARY KEY,
    password VARCHAR(255) NOT NULL
);


CREATE TABLE accounts (
    account_number BIGINT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    balance DECIMAL(10,2) NOT NULL,
    security_pin CHAR(4) NOT NULL
);

