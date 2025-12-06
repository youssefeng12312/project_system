-- 1. إنشاء قاعدة البيانات
CREATE DATABASE IF NOT EXISTS Clinic_System_DB;
USE Clinic_System_DB;

-- 2. جدول المسؤولين (Admin)
CREATE TABLE Admin (
    admin_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('SuperAdmin', 'Receptionist') DEFAULT 'Receptionist'
);

-- 3. جدول الأطباء (Doctors)
CREATE TABLE Doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(100) UNIQUE,
    schedule_details TEXT
);

-- 4. جدول المرضى (Patients)
CREATE TABLE Patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) UNIQUE,
    email VARCHAR(100) UNIQUE,
    dob DATE,
    gender ENUM('Male', 'Female'),
    address TEXT
);

-- 5. جدول المواعيد (Appointments)
CREATE TABLE Appointments (
    appointment_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    doctor_id INT,
    appointment_date DATETIME NOT NULL,
    status ENUM('Pending', 'Confirmed', 'Cancelled', 'Completed') DEFAULT 'Pending',
    reason TEXT,
    
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES Doctors(doctor_id) ON DELETE SET NULL
);

-- 6. السجلات الطبية (Medical Records)
CREATE TABLE Medical_Records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id INT UNIQUE, -- علاقة 1:1 مع الموعد
    diagnosis TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (appointment_id) REFERENCES Appointments(appointment_id) ON DELETE CASCADE
);

-- 7. الأدوية (Medicines)
CREATE TABLE Medicines (
    medicine_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    type VARCHAR(50),
    stock_quantity INT DEFAULT 0,
    price DECIMAL(10, 2),
    expiry_date DATE
);

-- 8. الروشتات (Prescriptions)
CREATE TABLE Prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    record_id INT,
    prescription_date DATE,
    instructions TEXT,
    
    FOREIGN KEY (record_id) REFERENCES Medical_Records(record_id) ON DELETE CASCADE
);

-- 9. تفاصيل الروشتة (Prescription Items) - جدول وسيط للعلاقة Many-to-Many
CREATE TABLE Prescription_Items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    prescription_id INT,
    medicine_id INT,
    dosage VARCHAR(100),
    duration VARCHAR(50),
    
    FOREIGN KEY (prescription_id) REFERENCES Prescriptions(prescription_id) ON DELETE CASCADE,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id) ON DELETE NO ACTION, -- الدواء لا يجب أن يحذف إذا كان مستخدماً في روشتة
    
    UNIQUE (prescription_id, medicine_id) -- لضمان عدم تكرار الدواء في الروشتة الواحدة
);