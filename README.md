# UMBC Parking Management System

This project implements a Parking Management System database for the University of Maryland, Baltimore County (UMBC).  
The system is designed to manage parking lots, parking spots, permits, vehicles, reservations, and parking violations.

The environment uses Docker to run PostgreSQL and pgAdmin.

---

## Requirements

You must have the following installed:

- Docker
- Docker Compose
- Web browser

---

## Start the System

Run the following command inside the project folder:

docker-compose up -d

This will start:

- PostgreSQL database
- pgAdmin web interface

---

## Stop the System

To stop the containers run:

docker-compose down

---

## Access pgAdmin

Open a browser and go to:

http://localhost:5050

Login credentials:

Email: admin@umbc.edu  
Password: admin123

---

## Connect PostgreSQL in pgAdmin

Add a new server in pgAdmin.

General Tab  
Name: UMBC Parking DB

Connection Tab

Host name: postgres  
Port: 5432  
Database: parking_db  
Username: admin  
Password: admin123

Click Save.

---

## Run SQL Scripts

Open Query Tool in pgAdmin and run the provided SQL files.

Example:

smoke_test.sql

This script confirms that the database can create tables, insert data, and retrieve records.