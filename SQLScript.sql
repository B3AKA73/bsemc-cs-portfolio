-- =============================================================================
-- DATABASE SETUP & SEED DATA
-- Target Database: sme_cs105
-- Project: Pulse & Frame Digital (Full-Service Digital Marketing Agency)
-- Author: Bea Kate D. Dulagan (CS105 - Information Management)
-- =============================================================================

CREATE DATABASE IF NOT EXISTS sme_cs105;
USE sme_cs105;

-- 1. Departments Table
CREATE TABLE IF NOT EXISTS Departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100) DEFAULT 'Main Building'
) ENGINE=InnoDB;

-- 2. Employees Table
CREATE TABLE IF NOT EXISTS Employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    department_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    hourly_rate DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (department_id) REFERENCES Departments(department_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 3. Clients Table
CREATE TABLE IF NOT EXISTS Clients (
    client_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    contact_person VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL
) ENGINE=InnoDB;

-- 4. Campaigns Table
CREATE TABLE IF NOT EXISTS Campaigns (
    campaign_id INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL,
    campaign_name VARCHAR(150) NOT NULL,
    budget DECIMAL(12, 2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (client_id) REFERENCES Clients(client_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 5. Deliverables Table
CREATE TABLE IF NOT EXISTS Deliverables (
    deliverable_id INT AUTO_INCREMENT PRIMARY KEY,
    campaign_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    due_date DATE NOT NULL,
    approval_status ENUM('Pending', 'In Progress', 'Approved', 'Rejected') DEFAULT 'Pending',
    asset_url VARCHAR(255) DEFAULT NULL,
    FOREIGN KEY (campaign_id) REFERENCES Campaigns(campaign_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 6. DeliverableAssignments Table (Junction Table)
CREATE TABLE IF NOT EXISTS DeliverableAssignments (
    assignment_id INT AUTO_INCREMENT PRIMARY KEY,
    deliverable_id INT NOT NULL,
    employee_id INT NOT NULL,
    task_role VARCHAR(50) NOT NULL,
    hours_logged DECIMAL(6, 2) DEFAULT 0.00,
    FOREIGN KEY (deliverable_id) REFERENCES Deliverables(deliverable_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    UNIQUE KEY unique_assignment (deliverable_id, employee_id)
) ENGINE=InnoDB;

-- 7. Invoices Table
CREATE TABLE IF NOT EXISTS Invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    campaign_id INT NOT NULL,
    total_amount DECIMAL(12, 2) NOT NULL,
    issue_date DATE NOT NULL,
    payment_status ENUM('Unpaid', 'Paid', 'Overdue') DEFAULT 'Unpaid',
    FOREIGN KEY (campaign_id) REFERENCES Campaigns(campaign_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =============================================================================
-- SEED BASELINE DATA
-- =============================================================================

INSERT INTO Departments (department_name) VALUES
    ('Creative Production'),
    ('Performance Marketing');

INSERT INTO Employees (department_id, first_name, last_name, email, hourly_rate) VALUES
    (1, 'Alex', 'Rivera', 'alex.rivera@pulseandframe.com', 45.00),
    (2, 'Samantha', 'Cruz', 'samantha.cruz@pulseandframe.com', 50.00);

INSERT INTO Clients (company_name, contact_person, email, phone) VALUES
    ('Apex Retail', 'Jordan Lee', 'jordan@apexretail.com', '+639171234567');

INSERT INTO Campaigns (client_id, campaign_name, budget, start_date, end_date) VALUES
    (1, 'Q4 Holiday Product Push', 150000.00, '2024-10-01', '2024-12-31');

-- =============================================================================
-- LIVE DEMO SQL EXECUTIONS (CRUD)
-- =============================================================================

-- DEMO STEP 1: CREATE (Insert a new campaign deliverable record)
INSERT INTO Deliverables (campaign_id, title, due_date, approval_status, asset_url)
VALUES (1, 'Q4 Hero Video Edit', '2024-11-15', 'In Progress', 'https://drive.google.com/file/d/raw_edit_v1');

-- DEMO STEP 2: READ (Multi-table join combining Clients, Campaigns & Deliverables)
SELECT
    c.company_name AS Client,
    cmp.campaign_name AS Campaign,
    d.title AS Deliverable,
    d.due_date AS DueDate,
    d.approval_status AS Status
FROM Deliverables d
INNER JOIN Campaigns cmp ON d.campaign_id = cmp.campaign_id
INNER JOIN Clients c ON cmp.client_id = c.client_id
WHERE cmp.campaign_id = 1;

-- DEMO STEP 3: UPDATE (Modify deliverable approval status and asset link)
UPDATE Deliverables
SET
    approval_status = 'Approved',
    asset_url = 'https://drive.google.com/file/d/final_hero_video_approved'
WHERE deliverable_id = 1;

-- Verify the update
SELECT deliverable_id, title, approval_status, asset_url
FROM Deliverables
WHERE deliverable_id = 1;

-- DEMO STEP 4: DELETE (Insert a temp record, delete it, and verify deletion)
INSERT INTO Deliverables (campaign_id, title, due_date, approval_status)
VALUES (1, 'Temp Draft Social Post', '2024-11-01', 'Pending');

DELETE FROM Deliverables
WHERE title = 'Temp Draft Social Post';

-- Verify deletion
SELECT *
FROM Deliverables
WHERE title = 'Temp Draft Social Post';