
CREATE TABLE societies (
    society_id VARCHAR(5) PRIMARY KEY,
    society_name VARCHAR(100) NOT NULL,
    society_address TEXT NOT NULL,
    society_city VARCHAR(50) NOT NULL,
    society_pincode VARCHAR(10) NOT NULL,
    society_email VARCHAR(100) UNIQUE,
    society_phone VARCHAR(15) NOT NULL,
    standard_rate DECIMAL(10,2) NOT NULL,
    late_fee_percent DECIMAL(5,2) DEFAULT 0,
    billing_cycle VARCHAR(20) DEFAULT 'MONTHLY',
    society_status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE society_features (
    config_id VARCHAR(5) PRIMARY KEY,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    has_block_secretary BOOLEAN DEFAULT FALSE,
    has_nominee BOOLEAN DEFAULT TRUE,
    has_security BOOLEAN DEFAULT TRUE
);
CREATE TABLE blocks (
    block_id VARCHAR(5) PRIMARY KEY,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    block_name VARCHAR(50) NOT NULL
);
CREATE TABLE flats (
    flat_id VARCHAR(5) PRIMARY KEY,
    block_id VARCHAR(5) REFERENCES blocks(block_id) ON DELETE CASCADE,
    flat_number VARCHAR(20) NOT NULL,
    floor_number INT NOT NULL
);
CREATE TABLE roles (
    role_id VARCHAR(5) PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE users (
    user_id VARCHAR(5) PRIMARY KEY,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    user_name VARCHAR(100) NOT NULL,
    user_phone CHAR(10) UNIQUE NOT NULL,
    user_email VARCHAR(100) UNIQUE,
    role_id VARCHAR(5) REFERENCES roles(role_id),
    password VARCHAR(255) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE
);
CREATE TABLE resident (
    resident_id VARCHAR(6) PRIMARY KEY,
    user_id VARCHAR(5) REFERENCES users(user_id) ON DELETE CASCADE,
    flat_id VARCHAR(5) REFERENCES flats(flat_id) ON DELETE CASCADE,
    move_in_date DATE NOT NULL
);
CREATE TABLE tenant (
    tenant_id VARCHAR(6) PRIMARY KEY,
    user_id VARCHAR(5) REFERENCES users(user_id) ON DELETE CASCADE,
    flat_id VARCHAR(5) REFERENCES flats(flat_id) ON DELETE CASCADE,
    owner_id VARCHAR(5) REFERENCES users(user_id),
    custom_maintenance DECIMAL(10,2) DEFAULT NULL,
    status VARCHAR(20) DEFAULT 'active',
    move_in_date DATE NOT NULL,
    move_out_date DATE DEFAULT NULL
);
CREATE TABLE society_committee (
    committee_id VARCHAR(6) PRIMARY KEY,
    user_id VARCHAR(5) REFERENCES users(user_id) ON DELETE CASCADE,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    role_id VARCHAR(5) REFERENCES roles(role_id),
    election_date DATE NOT NULL,
    term_end DATE DEFAULT NULL,
    status VARCHAR(20) DEFAULT 'Active'
);
CREATE TABLE committee_change (
    request_id VARCHAR(6) PRIMARY KEY,
    requested_by VARCHAR(5) REFERENCES users(user_id),
    target_user VARCHAR(5) REFERENCES users(user_id),
    new_role_id VARCHAR(5) REFERENCES roles(role_id),
    admin_id VARCHAR(5) REFERENCES users(user_id),
    status VARCHAR(20) DEFAULT 'Pending'
);
-- Tracks specific stay records for residents
CREATE TABLE occupancy (
    occupancy_id VARCHAR(5) PRIMARY KEY,
    flat_id VARCHAR(5) REFERENCES flats(flat_id) ON DELETE CASCADE,
    resident_id VARCHAR(6) REFERENCES resident(resident_id) ON DELETE CASCADE,
    occupancy_type VARCHAR(50) NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE
);

-- Tracks nominees/emergency contacts for residents
CREATE TABLE nominee (
    nominee_id VARCHAR(5) PRIMARY KEY,
    resident_id VARCHAR(6) REFERENCES resident(resident_id) ON DELETE CASCADE,
    nominee_name VARCHAR(100) NOT NULL,
    relationship VARCHAR(50) NOT NULL,
    phone CHAR(10) NOT NULL,
    email VARCHAR(100),
    address TEXT NOT NULL
);
-- Master list of visitors
CREATE TABLE visitor (
    visitor_id VARCHAR(5) PRIMARY KEY,
    visitor_name VARCHAR(100) NOT NULL,
    visitor_phone CHAR(10) NOT NULL
);

-- Logs every entry/exit event
CREATE TABLE visitor_logs (
    log_id SERIAL PRIMARY KEY, -- Changed to SERIAL for standard auto-increment
    visitor_id VARCHAR(5) REFERENCES visitor(visitor_id),
    flat_id VARCHAR(5) REFERENCES flats(flat_id),
    entry_time TIMESTAMP NOT NULL,
    exit_time TIMESTAMP,
    purpose VARCHAR(200) NOT NULL,
    recorded_by VARCHAR(5) REFERENCES users(user_id)
);

-- Resident vehicle and parking spot tracking
CREATE TABLE vehicle (
    vehicle_id VARCHAR(6) PRIMARY KEY,
    resident_id VARCHAR(6) REFERENCES resident(resident_id) ON DELETE CASCADE,
    vehicle_number VARCHAR(20) UNIQUE NOT NULL,
    vehicle_type VARCHAR(20) NOT NULL,
    vehicle_allotment_number VARCHAR(50) NOT NULL
);
-- Records for society meetings and minutes (MOM)
CREATE TABLE meeting (
    meeting_id VARCHAR(6) PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    agenda TEXT NOT NULL,
    meeting_date DATE NOT NULL,
    start_time TIME NOT NULL,
    location VARCHAR(100) NOT NULL,
    organized_by VARCHAR(5) REFERENCES users(user_id),
    minutes_doc TEXT -- Link to PDF
);

-- Master list of society infrastructure
CREATE TABLE asset (
    asset_id VARCHAR(5) PRIMARY KEY,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    asset_name VARCHAR(100) NOT NULL,
    asset_type VARCHAR(50) NOT NULL,
    asset_location VARCHAR(100) NOT NULL,
    purchase_date DATE NOT NULL
);

-- Repair and service history for assets
CREATE TABLE asset_maintenance (
    maintenance_id VARCHAR(6) PRIMARY KEY,
    asset_id VARCHAR(5) REFERENCES asset(asset_id) ON DELETE CASCADE,
    description TEXT NOT NULL,
    maintenance_date DATE NOT NULL,
    maintenance_cost DECIMAL(10,2) NOT NULL,
    recorded_by VARCHAR(6) REFERENCES resident(resident_id)
);
-- Master list of society facilities
CREATE TABLE amenity (
    amenity_id VARCHAR(6) PRIMARY KEY,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    amenity_name VARCHAR(100) NOT NULL,
    amenity_location VARCHAR(100) NOT NULL,
    amenity_capacity INT NOT NULL,
    amenity_status VARCHAR(20) DEFAULT 'available'
);

-- Tracks resident reservations for specific facilities
CREATE TABLE amenity_booking (
    booking_id VARCHAR(6) PRIMARY KEY,
    amenity_id VARCHAR(6) REFERENCES amenity(amenity_id) ON DELETE CASCADE,
    resident_id VARCHAR(6) REFERENCES resident(resident_id) ON DELETE CASCADE,
    booking_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    payment_deadline TIMESTAMP,
    payment_id VARCHAR(5) -- Will link to a payments table later
);
-- Feedback and maintenance requests from residents
CREATE TABLE complaint (
    complaint_id VARCHAR(5) PRIMARY KEY,
    resident_id VARCHAR(6) REFERENCES resident(resident_id) ON DELETE CASCADE,
    block_id VARCHAR(5) REFERENCES blocks(block_id) ON DELETE SET NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Official announcements from Admin/Committee
CREATE TABLE notice (
    notice_id VARCHAR(5) PRIMARY KEY,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    block_id VARCHAR(5) REFERENCES blocks(block_id) ON DELETE SET NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    created_by VARCHAR(5) REFERENCES users(user_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Monthly bills generated for residents
CREATE TABLE maintenance_bill (
    bill_id VARCHAR(6) PRIMARY KEY,
    flat_id VARCHAR(5) REFERENCES flats(flat_id) ON DELETE CASCADE,
    payer_id VARCHAR(5) REFERENCES users(user_id),
    bill_month VARCHAR(20) NOT NULL,
    payable_amount DECIMAL(10,2) NOT NULL,
    due_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'pending'
);

-- Tracking where the society's money is spent
CREATE TABLE society_expenses (
    expense_id VARCHAR(6) PRIMARY KEY,
    society_id VARCHAR(5) REFERENCES societies(society_id) ON DELETE CASCADE,
    expense_type VARCHAR(50) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_date DATE NOT NULL,
    description TEXT
);
-- Tracks every financial transaction
CREATE TABLE payment (
    payment_id VARCHAR(5) PRIMARY KEY,
    resident_id VARCHAR(6) REFERENCES resident(resident_id) ON DELETE CASCADE,
    bill_id VARCHAR(6) DEFAULT NULL, -- Can link to maintenance_bill
    payment_type VARCHAR(20) NOT NULL, -- e.g., 'Maintenance' or 'Amenity'
    amount DECIMAL(10,2) NOT NULL,
    payment_method VARCHAR(20) NOT NULL, -- e.g., 'UPI', 'Cash'
    status VARCHAR(20) DEFAULT 'pending',
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Official record for every successful payment
CREATE TABLE payment_receipt (
    receipt_id VARCHAR(6) PRIMARY KEY,
    payment_id VARCHAR(5) REFERENCES payment(payment_id) ON DELETE CASCADE,
    receipt_number VARCHAR(50) UNIQUE NOT NULL,
    generated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
-- Emergency and unauthorized entry notifications
CREATE TABLE security_alerts (
    alert_id VARCHAR(6) PRIMARY KEY,
    alert_type VARCHAR(50) NOT NULL, -- e.g., 'Emergency'
    description TEXT NOT NULL,
    triggered_by VARCHAR(5) REFERENCES users(user_id),
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Community tracking for misplaced belongings
CREATE TABLE lost_found_item (
    item_id VARCHAR(5) PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    item_description TEXT NOT NULL,
    item_status VARCHAR(20) NOT NULL, -- e.g., 'lost', 'found', 'claimed'
    reported_by VARCHAR(5) REFERENCES users(user_id),
    handled_by VARCHAR(5) REFERENCES users(user_id),
    item_location VARCHAR(100) NOT NULL,
    reported_date DATE NOT NULL
);
-- The main voting topic
CREATE TABLE polls (
    poll_id VARCHAR(6) PRIMARY KEY,
    poll_title VARCHAR(150) NOT NULL,
    poll_description TEXT NOT NULL,
    created_by VARCHAR(5) REFERENCES users(user_id),
    end_date DATE NOT NULL,
    status VARCHAR(20) DEFAULT 'active'
);

-- Individual choices within a poll (e.g., 'Agree', 'Disagree')
CREATE TABLE polls_option (
    option_id VARCHAR(5) PRIMARY KEY,
    poll_id VARCHAR(6) REFERENCES polls(poll_id) ON DELETE CASCADE,
    option_text VARCHAR(100) NOT NULL
);

-- Individual votes cast by residents
CREATE TABLE polls_response (
    response_id VARCHAR(6) PRIMARY KEY,
    poll_id VARCHAR(6) REFERENCES polls(poll_id) ON DELETE CASCADE,
    option_id VARCHAR(5) REFERENCES polls_option(option_id) ON DELETE CASCADE,
    user_id VARCHAR(5) REFERENCES users(user_id) ON DELETE CASCADE,
    voted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE admin (
    a_id SERIAL PRIMARY KEY,
    a_username VARCHAR(255) NOT NULL,
    a_email VARCHAR(255) UNIQUE NOT NULL,
    a_password VARCHAR(255) NOT NULL
);