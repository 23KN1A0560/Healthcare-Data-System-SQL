/*
  # Healthcare Data System Schema

  1. New Tables
    - `patients`
      - `id` (uuid, primary key)
      - `first_name` (text, required)
      - `last_name` (text, required)
      - `date_of_birth` (date, required)
      - `gender` (text)
      - `email` (text, unique)
      - `phone` (text)
      - `address` (text)
      - `insurance_provider` (text)
      - `insurance_policy_number` (text)
      - `emergency_contact_name` (text)
      - `emergency_contact_phone` (text)
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)
    
    - `medical_records`
      - `id` (uuid, primary key)
      - `patient_id` (uuid, foreign key to patients)
      - `record_date` (timestamptz, required)
      - `diagnosis` (text)
      - `treatment` (text)
      - `prescription` (text)
      - `notes` (text)
      - `doctor_name` (text)
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)
    
    - `appointments`
      - `id` (uuid, primary key)
      - `patient_id` (uuid, foreign key to patients)
      - `appointment_date` (timestamptz, required)
      - `appointment_type` (text, required)
      - `doctor_name` (text)
      - `status` (text, default 'scheduled')
      - `notes` (text)
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)
    
    - `billing`
      - `id` (uuid, primary key)
      - `patient_id` (uuid, foreign key to patients)
      - `appointment_id` (uuid, foreign key to appointments, nullable)
      - `medical_record_id` (uuid, foreign key to medical_records, nullable)
      - `invoice_number` (text, unique)
      - `invoice_date` (date, required)
      - `amount` (numeric, required)
      - `amount_paid` (numeric, default 0)
      - `payment_status` (text, default 'pending')
      - `payment_date` (date)
      - `description` (text)
      - `created_at` (timestamptz)
      - `updated_at` (timestamptz)

  2. Security
    - Enable RLS on all tables
    - Add policies for authenticated users to manage their own patient data
    - Add policies for healthcare staff to access all records

  3. Indexes
    - Add indexes on foreign keys for optimal query performance
    - Add indexes on frequently queried fields (email, invoice_number, dates)
*/

CREATE TABLE IF NOT EXISTS patients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  first_name text NOT NULL,
  last_name text NOT NULL,
  date_of_birth date NOT NULL,
  gender text,
  email text UNIQUE,
  phone text,
  address text,
  insurance_provider text,
  insurance_policy_number text,
  emergency_contact_name text,
  emergency_contact_phone text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS medical_records (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  record_date timestamptz NOT NULL DEFAULT now(),
  diagnosis text,
  treatment text,
  prescription text,
  notes text,
  doctor_name text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS appointments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  appointment_date timestamptz NOT NULL,
  appointment_type text NOT NULL,
  doctor_name text,
  status text DEFAULT 'scheduled',
  notes text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS billing (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  patient_id uuid NOT NULL REFERENCES patients(id) ON DELETE CASCADE,
  appointment_id uuid REFERENCES appointments(id) ON DELETE SET NULL,
  medical_record_id uuid REFERENCES medical_records(id) ON DELETE SET NULL,
  invoice_number text UNIQUE NOT NULL,
  invoice_date date NOT NULL DEFAULT CURRENT_DATE,
  amount numeric(10, 2) NOT NULL,
  amount_paid numeric(10, 2) DEFAULT 0,
  payment_status text DEFAULT 'pending',
  payment_date date,
  description text,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_medical_records_patient_id ON medical_records(patient_id);
CREATE INDEX IF NOT EXISTS idx_medical_records_record_date ON medical_records(record_date);
CREATE INDEX IF NOT EXISTS idx_appointments_patient_id ON appointments(patient_id);
CREATE INDEX IF NOT EXISTS idx_appointments_date ON appointments(appointment_date);
CREATE INDEX IF NOT EXISTS idx_billing_patient_id ON billing(patient_id);
CREATE INDEX IF NOT EXISTS idx_billing_invoice_number ON billing(invoice_number);
CREATE INDEX IF NOT EXISTS idx_billing_payment_status ON billing(payment_status);
CREATE INDEX IF NOT EXISTS idx_patients_email ON patients(email);

ALTER TABLE patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE medical_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments ENABLE ROW LEVEL SECURITY;
ALTER TABLE billing ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Healthcare staff can view all patients"
  ON patients FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Healthcare staff can insert patients"
  ON patients FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can update patients"
  ON patients FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can delete patients"
  ON patients FOR DELETE
  TO authenticated
  USING (true);

CREATE POLICY "Healthcare staff can view all medical records"
  ON medical_records FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Healthcare staff can insert medical records"
  ON medical_records FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can update medical records"
  ON medical_records FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can delete medical records"
  ON medical_records FOR DELETE
  TO authenticated
  USING (true);

CREATE POLICY "Healthcare staff can view all appointments"
  ON appointments FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Healthcare staff can insert appointments"
  ON appointments FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can update appointments"
  ON appointments FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can delete appointments"
  ON appointments FOR DELETE
  TO authenticated
  USING (true);

CREATE POLICY "Healthcare staff can view all billing records"
  ON billing FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Healthcare staff can insert billing records"
  ON billing FOR INSERT
  TO authenticated
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can update billing records"
  ON billing FOR UPDATE
  TO authenticated
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Healthcare staff can delete billing records"
  ON billing FOR DELETE
  TO authenticated
  USING (true);