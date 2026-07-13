SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

-- 1. CLEAN UP ALL OLD DATA
PRINT 'Cleaning up old clinical and user data...';

DELETE FROM audit.EntityAccessLogs;
DELETE FROM audit.AuditLogs;
DELETE FROM [identity].SecurityEvents;
DELETE FROM [identity].UserSessions;
DELETE FROM [identity].RefreshTokens;
DELETE FROM lab.LabResultItems;
DELETE FROM lab.Specimens;
DELETE FROM lab.LabOrders;
DELETE FROM imaging.ImagingReports;
DELETE FROM imaging.ImagingOrders;
DELETE FROM billing.Refunds;
DELETE FROM billing.InsuranceClaims;
DELETE FROM billing.Payments;
DELETE FROM billing.InvoiceItems;
DELETE FROM billing.Invoices;
DELETE FROM pharmacy.InventoryTransactions;
DELETE FROM pharmacy.InventoryBatches;
DELETE FROM pharmacy.Dispensings;
DELETE FROM pharmacy.PrescriptionItems;
DELETE FROM pharmacy.Prescriptions;
DELETE FROM emr.ClinicalDocuments;
DELETE FROM emr.ChronicConditions;
DELETE FROM emr.Allergies;
DELETE FROM emr.ClinicalNotes;
DELETE FROM emr.Diagnoses;
DELETE FROM emr.VitalSigns;
DELETE FROM emr.OrderHeaders;
DELETE FROM emr.Encounters;
DELETE FROM scheduling.QueueTickets;
DELETE FROM scheduling.CheckIns;
DELETE FROM scheduling.Appointments;
DELETE FROM scheduling.AppointmentSlots;
DELETE FROM org.DoctorSchedules;
DELETE FROM org.DoctorProfiles;
DELETE FROM org.StaffProfiles;
DELETE FROM patient.PatientConsents;
DELETE FROM patient.PatientInsurancePolicies;
DELETE FROM patient.PatientEmergencyContacts;
DELETE FROM patient.PatientContacts;
DELETE FROM patient.PatientIdentifiers;
DELETE FROM patient.PatientAccounts;
DELETE FROM patient.Patients;
DELETE FROM [identity].UserRoles;
DELETE FROM [identity].Users;

-- 2. FETCH METADATA GUIDS
DECLARE @OpdDeptId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Departments WHERE DepartmentCode = 'OPD');
DECLARE @LabDeptId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Departments WHERE DepartmentCode = 'LAB');
DECLARE @ImgDeptId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Departments WHERE DepartmentCode = 'IMG');
DECLARE @PhaDeptId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Departments WHERE DepartmentCode = 'PHA');

DECLARE @GenSpecId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Specialties WHERE SpecialtyCode = 'GEN');
DECLARE @CardSpecId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Specialties WHERE SpecialtyCode = 'CARD');
DECLARE @ObgynSpecId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Specialties WHERE SpecialtyCode = 'OBGYN');
DECLARE @PedSpecId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Specialties WHERE SpecialtyCode = 'PED');

DECLARE @Clinic01Id UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Clinics WHERE ClinicCode = 'CLN-01');
DECLARE @Clinic02Id UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Clinics WHERE ClinicCode = 'CLN-02');

-- Default password hash for '123456'
DECLARE @PasswordHash NVARCHAR(255) = '$2a$11$Um9s9E6FMMXBU96niwJTVugama.vZhZDaNyWQPc5fC0Bp90krJIHq';
DECLARE @NowUtc DATETIME2 = SYSUTCDATETIME();
DECLARE @TodayLocal DATE = CONVERT(DATE, DATEADD(HOUR, 7, @NowUtc));

-- Print status
PRINT 'Metadata and variables initialized.';

--------------------------------------------------------------------------------
-- 3. SEED ADMIN
--------------------------------------------------------------------------------
PRINT 'Seeding Admin account...';
DECLARE @AdminId UNIQUEIDENTIFIER = '11111111-1111-1111-1111-111111111111';
DECLARE @AdminStaffId UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000000001';

INSERT INTO [identity].Users (Id, Username, Email, PasswordHash, PrimaryRoleCode, IsActive, EmailVerifiedAtUtc, CreatedAtUtc, UpdatedAtUtc)
VALUES (@AdminId, 'admin', 'admin@erm.local', @PasswordHash, 'Admin', 1, @NowUtc, DATEADD(DAY, -120, @NowUtc), @NowUtc);

INSERT INTO [identity].UserRoles (UserId, RoleCode, GrantedAtUtc, GrantedByUserId)
VALUES (@AdminId, 'Admin', DATEADD(DAY, -120, @NowUtc), @AdminId);

INSERT INTO org.StaffProfiles (Id, UserId, StaffCode, FullName, DepartmentId, Phone, Email, HireDate, IsActive, CreatedAtUtc)
VALUES (@AdminStaffId, @AdminId, 'ADM001', N'Quản trị viên hệ thống', @OpdDeptId, '0908111001', 'admin@erm.local', CAST('2023-01-10' AS DATE), 1, DATEADD(DAY, -120, @NowUtc));


--------------------------------------------------------------------------------
-- 4. SEED 8 DOCTORS
--------------------------------------------------------------------------------
PRINT 'Seeding 8 Doctor accounts & profiles...';

-- Declare Doctor IDs
DECLARE @DocId1 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222001', @DocStaffId1 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002001', @DocProfileId1 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002001';
DECLARE @DocId2 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222002', @DocStaffId2 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002002', @DocProfileId2 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002002';
DECLARE @DocId3 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222003', @DocStaffId3 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002003', @DocProfileId3 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002003';
DECLARE @DocId4 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222004', @DocStaffId4 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002004', @DocProfileId4 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002004';
DECLARE @DocId5 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222005', @DocStaffId5 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002005', @DocProfileId5 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002005';
DECLARE @DocId6 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222006', @DocStaffId6 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002006', @DocProfileId6 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002006';
DECLARE @DocId7 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222007', @DocStaffId7 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002007', @DocProfileId7 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002007';
DECLARE @DocId8 UNIQUEIDENTIFIER = '22222222-2222-2222-2222-222222222008', @DocStaffId8 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000002008', @DocProfileId8 UNIQUEIDENTIFIER = '20000000-0000-0000-0000-000000002008';

-- Insert Users
INSERT INTO [identity].Users (Id, Username, Email, PasswordHash, PrimaryRoleCode, IsActive, CreatedAtUtc) VALUES
(@DocId1, 'doctor01', 'doctor01@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc),
(@DocId2, 'doctor02', 'doctor02@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc),
(@DocId3, 'doctor03', 'doctor03@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc),
(@DocId4, 'doctor04', 'doctor04@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc),
(@DocId5, 'doctor05', 'doctor05@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc),
(@DocId6, 'doctor06', 'doctor06@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc),
(@DocId7, 'doctor07', 'doctor07@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc),
(@DocId8, 'doctor08', 'doctor08@erm.local', @PasswordHash, 'Doctor', 1, @NowUtc);

-- Insert UserRoles
INSERT INTO [identity].UserRoles (UserId, RoleCode, GrantedAtUtc, GrantedByUserId) VALUES
(@DocId1, 'Doctor', @NowUtc, @AdminId),
(@DocId2, 'Doctor', @NowUtc, @AdminId),
(@DocId3, 'Doctor', @NowUtc, @AdminId),
(@DocId4, 'Doctor', @NowUtc, @AdminId),
(@DocId5, 'Doctor', @NowUtc, @AdminId),
(@DocId6, 'Doctor', @NowUtc, @AdminId),
(@DocId7, 'Doctor', @NowUtc, @AdminId),
(@DocId8, 'Doctor', @NowUtc, @AdminId);

-- Insert StaffProfiles
INSERT INTO org.StaffProfiles (Id, UserId, StaffCode, FullName, DepartmentId, Phone, Email, HireDate, IsActive, CreatedAtUtc) VALUES
(@DocStaffId1, @DocId1, 'BS001', N'Nguyễn Văn An', @OpdDeptId, '0901230001', 'doctor01@erm.local', '2020-03-15', 1, @NowUtc),
(@DocStaffId2, @DocId2, 'BS002', N'Trần Thị Bình', @OpdDeptId, '0901230002', 'doctor02@erm.local', '2021-04-10', 1, @NowUtc),
(@DocStaffId3, @DocId3, 'BS003', N'Phạm Minh Châu', @OpdDeptId, '0901230003', 'doctor03@erm.local', '2019-06-22', 1, @NowUtc),
(@DocStaffId4, @DocId4, 'BS004', N'Lê Hoàng Dũng', @OpdDeptId, '0901230004', 'doctor04@erm.local', '2022-01-11', 1, @NowUtc),
(@DocStaffId5, @DocId5, 'BS005', N'Hoàng Thanh Đạt', @OpdDeptId, '0901230005', 'doctor05@erm.local', '2023-02-14', 1, @NowUtc),
(@DocStaffId6, @DocId6, 'BS006', N'Vũ Quốc Hải', @OpdDeptId, '0901230006', 'doctor06@erm.local', '2018-09-01', 1, @NowUtc),
(@DocStaffId7, @DocId7, 'BS007', N'Đỗ Thuỳ Giang', @OpdDeptId, '0901230007', 'doctor07@erm.local', '2021-07-19', 1, @NowUtc),
(@DocStaffId8, @DocId8, 'BS008', N'Bùi Tiến Hùng', @OpdDeptId, '0901230008', 'doctor08@erm.local', '2020-11-05', 1, @NowUtc);

-- Insert DoctorProfiles
-- specialties: 1, 5 -> GEN (Nội tổng quát); 2, 6 -> CARD (Tim mạch); 3, 7 -> OBGYN (Sản phụ khoa); 4, 8 -> PED (Nhi khoa)
INSERT INTO org.DoctorProfiles (Id, StaffProfileId, SpecialtyId, LicenseNumber, Biography, YearsOfExperience, ConsultationFee, IsBookable) VALUES
(@DocProfileId1, @DocStaffId1, @GenSpecId, 'GEN-001', N'Bác sĩ chuyên khoa Nội tổng quát với hơn 6 năm kinh nghiệm khám chữa bệnh ban đầu.', 6, 150000, 1),
(@DocProfileId2, @DocStaffId2, @CardSpecId, 'CAR-002', N'Bác sĩ chuyên khoa Tim mạch chuyên sâu về chẩn đoán và điều trị tăng huyết áp, bệnh mạch vành.', 10, 250000, 1),
(@DocProfileId3, @DocStaffId3, @ObgynSpecId, 'OBG-003', N'Bác sĩ Sản phụ khoa tận tâm với nhiều năm kinh nghiệm chăm sóc sức khoẻ sinh sản, khám thai.', 8, 200000, 1),
(@DocProfileId4, @DocStaffId4, @PedSpecId, 'PED-004', N'Bác sĩ Nhi khoa yêu trẻ, kinh nghiệm điều trị các bệnh lý hô hấp, tiêu hoá trẻ em.', 5, 150000, 1),
(@DocProfileId5, @DocStaffId5, @GenSpecId, 'GEN-005', N'Bác sĩ chuyên khoa Nội, nhiều kinh nghiệm theo dõi các bệnh mãn tính như đái tháo đường.', 7, 150000, 1),
(@DocProfileId6, @DocStaffId6, @CardSpecId, 'CAR-006', N'Chuyên gia Tim mạch với hơn 15 năm kinh nghiệm lâm sàng và nghiên cứu tim mạch học.', 15, 350000, 1),
(@DocProfileId7, @DocStaffId7, @ObgynSpecId, 'OBG-007', N'Bác sĩ Sản phụ khoa chuyên tư vấn sức khoẻ tiền hôn nhân và điều trị vô sinh hiếm muộn.', 6, 200000, 1),
(@DocProfileId8, @DocStaffId8, @PedSpecId, 'PED-008', N'Bác sĩ Nhi khoa có chuyên môn cao về tư vấn dinh dưỡng và tiêm chủng cho trẻ nhỏ.', 9, 200000, 1);

-- Insert DoctorSchedules
-- Schedule each doctor with 2 shifts (morning & afternoon) on different days to ensure good test coverage.
DECLARE @SchId1 UNIQUEIDENTIFIER = NEWID(), @SchId2 UNIQUEIDENTIFIER = NEWID(), @SchId3 UNIQUEIDENTIFIER = NEWID(), @SchId4 UNIQUEIDENTIFIER = NEWID(), @SchId5 UNIQUEIDENTIFIER = NEWID(), @SchId6 UNIQUEIDENTIFIER = NEWID(), @SchId7 UNIQUEIDENTIFIER = NEWID(), @SchId8 UNIQUEIDENTIFIER = NEWID();
DECLARE @SchId9 UNIQUEIDENTIFIER = NEWID(), @SchId10 UNIQUEIDENTIFIER = NEWID(), @SchId11 UNIQUEIDENTIFIER = NEWID(), @SchId12 UNIQUEIDENTIFIER = NEWID(), @SchId13 UNIQUEIDENTIFIER = NEWID(), @SchId14 UNIQUEIDENTIFIER = NEWID(), @SchId15 UNIQUEIDENTIFIER = NEWID(), @SchId16 UNIQUEIDENTIFIER = NEWID();

INSERT INTO org.DoctorSchedules (Id, DoctorProfileId, ClinicId, DayOfWeek, StartTime, EndTime, SlotMinutes, ValidFrom, ValidTo, IsActive) VALUES
(@SchId1, @DocProfileId1, @Clinic01Id, 1, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Monday morning
(@SchId2, @DocProfileId1, @Clinic01Id, 3, '13:30', '17:00', 30, '2026-01-01', NULL, 1), -- Wednesday afternoon
(@SchId3, @DocProfileId2, @Clinic02Id, 1, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Monday morning
(@SchId4, @DocProfileId2, @Clinic02Id, 4, '13:30', '17:00', 30, '2026-01-01', NULL, 1), -- Thursday afternoon
(@SchId5, @DocProfileId3, @Clinic01Id, 2, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Tuesday morning
(@SchId6, @DocProfileId3, @Clinic01Id, 5, '13:30', '17:00', 30, '2026-01-01', NULL, 1), -- Friday afternoon
(@SchId7, @DocProfileId4, @Clinic02Id, 2, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Tuesday morning
(@SchId8, @DocProfileId4, @Clinic02Id, 4, '13:30', '17:00', 30, '2026-01-01', NULL, 1), -- Thursday afternoon
(@SchId9, @DocProfileId5, @Clinic01Id, 3, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Wednesday morning
(@SchId10, @DocProfileId5, @Clinic01Id, 5, '13:30', '17:00', 30, '2026-01-01', NULL, 1), -- Friday afternoon
(@SchId11, @DocProfileId6, @Clinic02Id, 2, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Tuesday morning
(@SchId12, @DocProfileId6, @Clinic02Id, 5, '13:30', '17:00', 30, '2026-01-01', NULL, 1), -- Friday afternoon
(@SchId13, @DocProfileId7, @Clinic01Id, 4, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Thursday morning
(@SchId14, @DocProfileId7, @Clinic01Id, 6, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Saturday morning
(@SchId15, @DocProfileId8, @Clinic02Id, 3, '08:00', '11:30', 30, '2026-01-01', NULL, 1), -- Wednesday morning
(@SchId16, @DocProfileId8, @Clinic02Id, 6, '08:00', '11:30', 30, '2026-01-01', NULL, 1); -- Saturday morning


--------------------------------------------------------------------------------
-- 5. SEED 4 CASHIERS
--------------------------------------------------------------------------------
PRINT 'Seeding 4 Cashier accounts...';

DECLARE @CashierId1 UNIQUEIDENTIFIER = '33333333-3333-3333-3333-333333332001', @CashierStaffId1 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000003001';
DECLARE @CashierId2 UNIQUEIDENTIFIER = '33333333-3333-3333-3333-333333332002', @CashierStaffId2 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000003002';
DECLARE @CashierId3 UNIQUEIDENTIFIER = '33333333-3333-3333-3333-333333332003', @CashierStaffId3 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000003003';
DECLARE @CashierId4 UNIQUEIDENTIFIER = '33333333-3333-3333-3333-333333332004', @CashierStaffId4 UNIQUEIDENTIFIER = '10000000-0000-0000-0000-000000003004';

INSERT INTO [identity].Users (Id, Username, Email, PasswordHash, PrimaryRoleCode, IsActive, CreatedAtUtc) VALUES
(@CashierId1, 'cashier01', 'cashier01@erm.local', @PasswordHash, 'Cashier', 1, @NowUtc),
(@CashierId2, 'cashier02', 'cashier02@erm.local', @PasswordHash, 'Cashier', 1, @NowUtc),
(@CashierId3, 'cashier03', 'cashier03@erm.local', @PasswordHash, 'Cashier', 1, @NowUtc),
(@CashierId4, 'cashier04', 'cashier04@erm.local', @PasswordHash, 'Cashier', 1, @NowUtc);

INSERT INTO [identity].UserRoles (UserId, RoleCode, GrantedAtUtc, GrantedByUserId) VALUES
(@CashierId1, 'Cashier', @NowUtc, @AdminId),
(@CashierId2, 'Cashier', @NowUtc, @AdminId),
(@CashierId3, 'Cashier', @NowUtc, @AdminId),
(@CashierId4, 'Cashier', @NowUtc, @AdminId);

INSERT INTO org.StaffProfiles (Id, UserId, StaffCode, FullName, DepartmentId, Phone, Email, HireDate, IsActive, CreatedAtUtc) VALUES
(@CashierStaffId1, @CashierId1, 'TN001', N'Lê Thu Hằng', @OpdDeptId, '0902220001', 'cashier01@erm.local', '2022-04-01', 1, @NowUtc),
(@CashierStaffId2, @CashierId2, 'TN002', N'Võ Thành Tùng', @PhaDeptId, '0902220002', 'cashier02@erm.local', '2021-08-20', 1, @NowUtc),
(@CashierStaffId3, @CashierId3, 'TN003', N'Phạm Kiên Minh', @LabDeptId, '0902220003', 'cashier03@erm.local', '2022-02-11', 1, @NowUtc),
(@CashierStaffId4, @CashierId4, 'TN004', N'Nguyễn Hà My', @ImgDeptId, '0902220004', 'cashier04@erm.local', '2021-06-12', 1, @NowUtc);


--------------------------------------------------------------------------------
-- 6. SEED 12 PATIENTS
--------------------------------------------------------------------------------
PRINT 'Seeding 12 Patient accounts & medical records...';

-- Declare Patient IDs
DECLARE @PatId1 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444001', @PatHospitalId1 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004001';
DECLARE @PatId2 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444002', @PatHospitalId2 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004002';
DECLARE @PatId3 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444003', @PatHospitalId3 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004003';
DECLARE @PatId4 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444004', @PatHospitalId4 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004004';
DECLARE @PatId5 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444005', @PatHospitalId5 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004005';
DECLARE @PatId6 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444006', @PatHospitalId6 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004006';
DECLARE @PatId7 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444007', @PatHospitalId7 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004007';
DECLARE @PatId8 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444008', @PatHospitalId8 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004008';
DECLARE @PatId9 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444009', @PatHospitalId9 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004009';
DECLARE @PatId10 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444010', @PatHospitalId10 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004010';
DECLARE @PatId11 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444011', @PatHospitalId11 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004011';
DECLARE @PatId12 UNIQUEIDENTIFIER = '44444444-4444-4444-4444-444444444012', @PatHospitalId12 UNIQUEIDENTIFIER = '30000000-0000-0000-0000-000000004012';

-- Insert Users
INSERT INTO [identity].Users (Id, Username, Email, PasswordHash, PrimaryRoleCode, IsActive, CreatedAtUtc) VALUES
(@PatId1, 'patient01', 'patient01@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId2, 'patient02', 'patient02@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId3, 'patient03', 'patient03@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId4, 'patient04', 'patient04@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId5, 'patient05', 'patient05@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId6, 'patient06', 'patient06@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId7, 'patient07', 'patient07@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId8, 'patient08', 'patient08@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId9, 'patient09', 'patient09@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId10, 'patient10', 'patient10@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId11, 'patient11', 'patient11@erm.local', @PasswordHash, 'Patient', 1, @NowUtc),
(@PatId12, 'patient12', 'patient12@erm.local', @PasswordHash, 'Patient', 1, @NowUtc);

-- Insert UserRoles
INSERT INTO [identity].UserRoles (UserId, RoleCode, GrantedAtUtc, GrantedByUserId) VALUES
(@PatId1, 'Patient', @NowUtc, @AdminId),
(@PatId2, 'Patient', @NowUtc, @AdminId),
(@PatId3, 'Patient', @NowUtc, @AdminId),
(@PatId4, 'Patient', @NowUtc, @AdminId),
(@PatId5, 'Patient', @NowUtc, @AdminId),
(@PatId6, 'Patient', @NowUtc, @AdminId),
(@PatId7, 'Patient', @NowUtc, @AdminId),
(@PatId8, 'Patient', @NowUtc, @AdminId),
(@PatId9, 'Patient', @NowUtc, @AdminId),
(@PatId10, 'Patient', @NowUtc, @AdminId),
(@PatId11, 'Patient', @NowUtc, @AdminId),
(@PatId12, 'Patient', @NowUtc, @AdminId);

-- Insert Patients
INSERT INTO patient.Patients (Id, MedicalRecordNumber, FullName, DateOfBirth, Gender, Phone, Email, AddressLine1, Ward, District, Province, Nationality, IdentityNumber, Occupation, MaritalStatus, CreatedAtUtc) VALUES
(@PatHospitalId1, 'MRN-0001', N'Nguyễn Minh Anh', '1994-05-12', N'Female', '0901234501', 'patient01@erm.local', N'12 Nguyễn Huệ', N'Bến Nghé', N'Quận 1', N'TP.HCM', N'Việt Nam', '079123456781', N'Nhân viên văn phòng', N'Married', @NowUtc),
(@PatHospitalId2, 'MRN-0002', N'Trần Anh Tuấn', '1988-08-20', N'Male', '0901234502', 'patient02@erm.local', N'45 Lê Lợi', N'Bến Thành', N'Quận 1', N'TP.HCM', N'Việt Nam', '079123456782', N'Kỹ sư', N'Married', @NowUtc),
(@PatHospitalId3, 'MRN-0003', N'Phạm Thu Thuỷ', '1991-03-05', N'Female', '0901234503', 'patient03@erm.local', N'78 Nguyễn Thị Minh Khai', N'Đa Kao', N'Quận 1', N'TP.HCM', N'Việt Nam', '079123456783', N'Kế toán', N'Single', @NowUtc),
(@PatHospitalId4, 'MRN-0004', N'Lê Minh Triết', '1975-12-14', N'Male', '0901234504', 'patient04@erm.local', N'102 Cách Mạng Tháng Tám', N'Võ Thị Sáu', N'Quận 3', N'TP.HCM', N'Việt Nam', '079123456784', N'Kinh doanh', N'Married', @NowUtc),
(@PatHospitalId5, 'MRN-0005', N'Hoàng Kim Chi', '2019-10-02', N'Female', '0901234505', 'patient05@erm.local', N'230 Điện Biên Phủ', N'Võ Thị Sáu', N'Quận 3', N'TP.HCM', N'Việt Nam', NULL, N'Trẻ em', N'Single', @NowUtc),
(@PatHospitalId6, 'MRN-0006', N'Vũ Văn Hùng', '1962-07-25', N'Male', '0901234506', 'patient06@erm.local', N'56 Hoàng Văn Thụ', N'Phường 9', N'Phú Nhuận', N'TP.HCM', N'Việt Nam', '079123456786', N'Hưu trí', N'Married', @NowUtc),
(@PatHospitalId7, 'MRN-0007', N'Đỗ Mai Phương', '1995-11-09', N'Female', '0901234507', 'patient07@erm.local', N'89 Phan Xích Long', N'Phường 2', N'Phú Nhuận', N'TP.HCM', N'Việt Nam', '079123456787', N'Designer', N'Single', @NowUtc),
(@PatHospitalId8, 'MRN-0008', N'Bùi Minh Đức', '2016-04-18', N'Male', '0901234508', 'patient08@erm.local', N'120 Nguyễn Văn Trỗi', N'Phường 8', N'Phú Nhuận', N'TP.HCM', N'Việt Nam', NULL, N'Học sinh', N'Single', @NowUtc),
(@PatHospitalId9, 'MRN-0009', N'Nguyễn Bảo Ngọc', '1998-01-30', N'Female', '0901234509', 'patient09@erm.local', N'15 Lê Văn Sỹ', N'Phường 13', N'Quận 3', N'TP.HCM', N'Việt Nam', '079123456789', N'Sinh viên', N'Single', @NowUtc),
(@PatHospitalId10, 'MRN-0010', N'Trần Hoàng Long', '1985-05-15', N'Male', '0901234510', 'patient10@erm.local', N'78 Cộng Hoà', N'Phường 4', N'Tân Bình', N'TP.HCM', N'Việt Nam', '079123456710', N'Lập trình viên', N'Married', @NowUtc),
(@PatHospitalId11, 'MRN-0011', N'Phạm Thùy Dương', '1990-09-08', N'Female', '0901234511', 'patient11@erm.local', N'34 Trường Chinh', N'Phường 12', N'Tân Bình', N'TP.HCM', N'Việt Nam', '079123456711', N'Giáo viên', N'Married', @NowUtc),
(@PatHospitalId12, 'MRN-0012', N'Lê Đình Phong', '1970-02-28', N'Male', '0901234512', 'patient12@erm.local', N'90 Âu Cơ', N'Phường 10', N'Tân Bình', N'TP.HCM', N'Việt Nam', '079123456712', N'Tài xế', N'Married', @NowUtc);

-- Insert PatientAccounts
INSERT INTO patient.PatientAccounts (PatientId, UserId, ActivatedAtUtc, PortalStatus) VALUES
(@PatHospitalId1, @PatId1, @NowUtc, 'Active'),
(@PatHospitalId2, @PatId2, @NowUtc, 'Active'),
(@PatHospitalId3, @PatId3, @NowUtc, 'Active'),
(@PatHospitalId4, @PatId4, @NowUtc, 'Active'),
(@PatHospitalId5, @PatId5, @NowUtc, 'Active'),
(@PatHospitalId6, @PatId6, @NowUtc, 'Active'),
(@PatHospitalId7, @PatId7, @NowUtc, 'Active'),
(@PatHospitalId8, @PatId8, @NowUtc, 'Active'),
(@PatHospitalId9, @PatId9, @NowUtc, 'Active'),
(@PatHospitalId10, @PatId10, @NowUtc, 'Active'),
(@PatHospitalId11, @PatId11, @NowUtc, 'Active'),
(@PatHospitalId12, @PatId12, @NowUtc, 'Active');


--------------------------------------------------------------------------------
-- 7. SEED APPOINTMENT SLOTS AND APPOINTMENTS
--------------------------------------------------------------------------------
PRINT 'Seeding appointment slots and sample appointments...';

-- Declare dates relative to today
DECLARE @YesterdayUtc DATETIME2 = DATEADD(DAY, -1, @NowUtc);
DECLARE @TomorrowUtc DATETIME2 = DATEADD(DAY, 1, @NowUtc);

-- Declare slot IDs
DECLARE @Slot1Id UNIQUEIDENTIFIER = NEWID(), @Slot2Id UNIQUEIDENTIFIER = NEWID(), @Slot3Id UNIQUEIDENTIFIER = NEWID(), @Slot4Id UNIQUEIDENTIFIER = NEWID();

-- Insert Slots
INSERT INTO scheduling.AppointmentSlots (Id, DoctorScheduleId, SlotStartUtc, SlotEndUtc, Capacity, ReservedCount, SlotStatus) VALUES
(@Slot1Id, @SchId1, @YesterdayUtc, DATEADD(MINUTE, 30, @YesterdayUtc), 1, 1, 'Closed'),
(@Slot2Id, @SchId3, @YesterdayUtc, DATEADD(MINUTE, 30, @YesterdayUtc), 1, 1, 'Closed'),
(@Slot3Id, @SchId5, @NowUtc, DATEADD(MINUTE, 30, @NowUtc), 1, 1, 'Reserved'),
(@Slot4Id, @SchId7, @TomorrowUtc, DATEADD(MINUTE, 30, @TomorrowUtc), 1, 1, 'Reserved');

-- Declare Appointment IDs
DECLARE @App1Id UNIQUEIDENTIFIER = NEWID(), @App2Id UNIQUEIDENTIFIER = NEWID(), @App3Id UNIQUEIDENTIFIER = NEWID(), @App4Id UNIQUEIDENTIFIER = NEWID();

-- Insert Appointments
INSERT INTO scheduling.Appointments (Id, AppointmentNumber, PatientId, DoctorProfileId, ClinicId, AppointmentSlotId, AppointmentType, BookingChannel, Status, AppointmentStartUtc, AppointmentEndUtc, ChiefComplaint, Notes, CreatedByUserId, CreatedAtUtc) VALUES
(@App1Id, 'APT-0001', @PatHospitalId1, @DocProfileId1, @Clinic01Id, @Slot1Id, 'Consultation', 'Portal', 'Completed', @YesterdayUtc, DATEADD(MINUTE, 30, @YesterdayUtc), N'Đau dạ dày ê ẩm kéo dài 3 ngày', N'Khám lần đầu', @PatId1, DATEADD(DAY, -2, @NowUtc)),
(@App2Id, 'APT-0002', @PatHospitalId2, @DocProfileId2, @Clinic02Id, @Slot2Id, 'Consultation', 'Reception', 'Completed', @YesterdayUtc, DATEADD(MINUTE, 30, @YesterdayUtc), N'Đau thắt ngực khi gắng sức', N'Huyết áp cao', @CashierId1, DATEADD(DAY, -1, @NowUtc)),
(@App3Id, 'APT-0003', @PatHospitalId3, @DocProfileId3, @Clinic01Id, @Slot3Id, 'Consultation', 'Portal', 'CheckedIn', @NowUtc, DATEADD(MINUTE, 30, @NowUtc), N'Đau bụng dưới lâm râm', N'Theo dõi thai kỳ', @PatId3, @NowUtc),
(@App4Id, 'APT-0004', @PatHospitalId5, @DocProfileId4, @Clinic02Id, @Slot4Id, 'Consultation', 'CallCenter', 'Scheduled', @TomorrowUtc, DATEADD(MINUTE, 30, @TomorrowUtc), N'Sốt cao, ho khò khè', N'Bố mẹ đặt lịch', @CashierId1, @NowUtc);

-- CheckIns for CheckedIn Appointments
INSERT INTO scheduling.CheckIns (Id, AppointmentId, CheckInTimeUtc, CounterLabel, CheckInStatus) VALUES
(NEWID(), @App3Id, @NowUtc, N'Quầy tiếp đón 1', 'CheckedIn');

-- Queue tickets for CheckedIn
INSERT INTO scheduling.QueueTickets (Id, AppointmentId, QueueNumber, QueueStatus, CalledAtUtc, ServedAtUtc) VALUES
(NEWID(), @App3Id, 'GEN-101', 'Calling', @NowUtc, NULL);


--------------------------------------------------------------------------------
-- 8. SEED CLINICAL RECORDS (ENCOUNTERS, VITALS, DIAGNOSES, PRESCRIPTIONS)
--------------------------------------------------------------------------------
PRINT 'Seeding clinical records for completed appointments...';

DECLARE @Enc1Id UNIQUEIDENTIFIER = NEWID(), @Enc2Id UNIQUEIDENTIFIER = NEWID();

-- Encounters
INSERT INTO emr.Encounters (Id, EncounterNumber, PatientId, AppointmentId, DoctorProfileId, ClinicId, EncounterType, EncounterStatus, StartedAtUtc, EndedAtUtc, CreatedAtUtc) VALUES
(@Enc1Id, 'ENC-0001', @PatHospitalId1, @App1Id, @DocProfileId1, @Clinic01Id, 'Outpatient', 'Finalized', @YesterdayUtc, DATEADD(MINUTE, 30, @YesterdayUtc), @YesterdayUtc),
(@Enc2Id, 'ENC-0002', @PatHospitalId2, @App2Id, @DocProfileId2, @Clinic02Id, 'Outpatient', 'Finalized', @YesterdayUtc, DATEADD(MINUTE, 30, @YesterdayUtc), @YesterdayUtc);

-- Vital Signs
INSERT INTO emr.VitalSigns (Id, EncounterId, RecordedAtUtc, HeightCm, WeightKg, TemperatureC, PulseRate, RespiratoryRate, SystolicBp, DiastolicBp, OxygenSaturation) VALUES
(NEWID(), @Enc1Id, @YesterdayUtc, 165.0, 60.0, 36.8, 75, 18, 120, 80, 98.00),
(NEWID(), @Enc2Id, @YesterdayUtc, 172.0, 78.0, 36.6, 88, 20, 145, 95, 96.00);

-- Diagnoses
INSERT INTO emr.Diagnoses (Id, EncounterId, DiagnosisType, DiagnosisCode, DiagnosisName, IsPrimary, NotedAtUtc) VALUES
(NEWID(), @Enc1Id, 'Primary', 'K29.7', N'Viêm dạ dày, không xác định', 1, @YesterdayUtc),
(NEWID(), @Enc2Id, 'Primary', 'I10', N'Tăng huyết áp vô căn (nguyên phát)', 1, @YesterdayUtc);

-- Clinical Notes
INSERT INTO emr.ClinicalNotes (Id, EncounterId, NoteType, Subjective, Objective, Assessment, CarePlan, AuthoredByUserId, AuthoredAtUtc) VALUES
(NEWID(), @Enc1Id, 'Soap', N'Đau thượng vị vùng dạ dày, ợ chua nhẹ.', N'Bụng mềm, không chướng, ấn thượng vị đau nhẹ.', N'Theo dõi viêm dạ dày tá tràng.', N'Chế độ ăn thanh đạm, tránh cay nóng, uống thuốc đúng giờ. Tái khám sau 1 tuần.', @DocId1, @YesterdayUtc),
(NEWID(), @Enc2Id, 'Soap', N'Đau ngực trái nhẹ, đau tăng lên khi làm việc nặng.', N'Huyết áp đo tại quầy 145/95 mmHg, nhịp tim đều.', N'Tăng huyết áp độ 2.', N'Giảm ăn mặn, nghỉ ngơi, đo huyết áp mỗi ngày. Tái khám ngay nếu đau ngực dữ dội.', @DocId2, @YesterdayUtc);

-- Order Headers for pharmacy prescriptions
DECLARE @OrdHdr1Id UNIQUEIDENTIFIER = NEWID(), @OrdHdr2Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO emr.OrderHeaders (Id, EncounterId, OrderNumber, OrderCategory, OrderStatus, OrderedByUserId, OrderedAtUtc) VALUES
(@OrdHdr1Id, @Enc1Id, 'ORD-0001', 'Pharmacy', 'Completed', @DocId1, @YesterdayUtc),
(@OrdHdr2Id, @Enc2Id, 'ORD-0002', 'Pharmacy', 'Ordered', @DocId2, @YesterdayUtc);

-- Prescriptions
DECLARE @Pres1Id UNIQUEIDENTIFIER = NEWID(), @Pres2Id UNIQUEIDENTIFIER = NEWID();

INSERT INTO pharmacy.Prescriptions (Id, OrderHeaderId, PrescriptionNumber, Status, Notes, CreatedAtUtc) VALUES
(@Pres1Id, @OrdHdr1Id, 'RX-0001', 'Dispensed', N'Uống trước ăn 30 phút.', @YesterdayUtc),
(@Pres2Id, @OrdHdr2Id, 'RX-0002', 'Issued', N'Uống sau ăn no.', @YesterdayUtc);

-- Prescription Items
-- Fetch omeprazole or any medicine from pharmacy.Medicines
DECLARE @MedId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM pharmacy.Medicines WHERE DrugCode = 'MED-OME-20');
IF @MedId IS NULL
BEGIN
    SET @MedId = NEWID();
    INSERT INTO pharmacy.Medicines (Id, DrugCode, Name, GenericName, Strength, DosageForm, Unit, IsControlled, IsActive)
    VALUES (@MedId, 'MED-OME-20', N'Omeprazole 20mg', N'Omeprazole', N'20mg', N'Vên nang', N'Vên', 0, 1);
END

INSERT INTO pharmacy.PrescriptionItems (Id, PrescriptionId, MedicineId, DoseInstruction, Route, Frequency, DurationDays, Quantity, UnitPrice) VALUES
(NEWID(), @Pres1Id, @MedId, N'Uống 1 viên', N'Oral', N'Ngày 2 lần, sáng - tối', 7, 14.00, 5000.00),
(NEWID(), @Pres2Id, @MedId, N'Uống 1 viên', N'Oral', N'Ngày 1 lần vào buổi sáng', 30, 30.00, 5000.00);


--------------------------------------------------------------------------------
-- 9. SEED BILLING (INVOICES & PAYMENTS)
--------------------------------------------------------------------------------
PRINT 'Seeding invoices and payments...';

DECLARE @Inv1Id UNIQUEIDENTIFIER = NEWID(), @Inv2Id UNIQUEIDENTIFIER = NEWID();

-- Invoices
INSERT INTO billing.Invoices (Id, InvoiceNumber, PatientId, EncounterId, InvoiceStatus, CurrencyCode, SubtotalAmount, DiscountAmount, InsuranceAmount, TotalAmount, IssuedAtUtc, DueAtUtc) VALUES
(@Inv1Id, 'INV-0001', @PatHospitalId1, @Enc1Id, 'Paid', 'VND', 300000.00, 0.00, 0.00, 300000.00, @YesterdayUtc, DATEADD(DAY, 7, @YesterdayUtc)),
(@Inv2Id, 'INV-0002', @PatHospitalId2, @Enc2Id, 'Unpaid', 'VND', 550000.00, 50000.00, 0.00, 500000.00, @YesterdayUtc, DATEADD(DAY, 7, @YesterdayUtc));

-- Invoice Items
-- Fetch consultation service
DECLARE @ServiceId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM billing.ServiceCatalog WHERE ServiceCode = 'GEN_CONS');
IF @ServiceId IS NULL
BEGIN
    SET @ServiceId = NEWID();
    INSERT INTO billing.ServiceCatalog (Id, ServiceCode, Name, Category, UnitPrice, IsActive)
    VALUES (@ServiceId, 'GEN_CONS', N'Khám bệnh Nội tổng quát', 'Consultation', 150000.00, 1);
END

INSERT INTO billing.InvoiceItems (Id, InvoiceId, ServiceCatalogId, ItemType, Description, Quantity, UnitPrice, LineAmount) VALUES
(NEWID(), @Inv1Id, @ServiceId, 'Consultation', N'Khám Nội tổng quát - Bác sĩ Nguyễn Văn An', 1.00, 150000.00, 150000.00),
(NEWID(), @Inv1Id, NULL, 'Medicine', N'Thuốc Omeprazole 20mg (14 viên)', 14.00, 10714.28, 150000.00),
(NEWID(), @Inv2Id, @ServiceId, 'Consultation', N'Khám Tim mạch - Bác sĩ Trần Thị Bình', 1.00, 250000.00, 250000.00),
(NEWID(), @Inv2Id, NULL, 'Medicine', N'Thuốc và vật tư bổ trợ huyết áp', 1.00, 300000.00, 300000.00);

-- Payments
INSERT INTO billing.Payments (Id, InvoiceId, PaymentReference, PaymentMethod, GatewayProvider, Amount, PaymentStatus, PaidAtUtc, ReceivedByUserId, ExternalTransactionId) VALUES
(NEWID(), @Inv1Id, 'PAY-SEED-0001', 'Cash', 'MockGateway', 300000.00, 'Captured', @YesterdayUtc, @CashierId1, 'TXN-CASH-0001');

PRINT 'Seeding completed successfully!';
