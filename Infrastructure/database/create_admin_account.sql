SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

USE ERMSystemHospitalDb;
GO

DECLARE @NewAdminId UNIQUEIDENTIFIER = NEWID();
DECLARE @NewAdminStaffId UNIQUEIDENTIFIER = NEWID();
DECLARE @PasswordHash NVARCHAR(255) = '$2a$11$Um9s9E6FMMXBU96niwJTVugama.vZhZDaNyWQPc5fC0Bp90krJIHq'; -- Hash of '123456'
DECLARE @NowUtc DATETIME2 = GETUTCDATE();
DECLARE @OpdDeptId UNIQUEIDENTIFIER = (SELECT TOP 1 Id FROM org.Departments WHERE DepartmentCode = 'OPD');

IF NOT EXISTS (SELECT 1 FROM [identity].Users WHERE Username = 'admin2')
BEGIN
    INSERT INTO [identity].Users (Id, Username, Email, PasswordHash, PrimaryRoleCode, IsActive, EmailVerifiedAtUtc, CreatedAtUtc, UpdatedAtUtc)
    VALUES (@NewAdminId, 'admin2', 'admin2@erm.local', @PasswordHash, 'Admin', 1, @NowUtc, @NowUtc, @NowUtc);

    INSERT INTO [identity].UserRoles (UserId, RoleCode, GrantedAtUtc, GrantedByUserId)
    VALUES (@NewAdminId, 'Admin', @NowUtc, @NewAdminId);

    INSERT INTO org.StaffProfiles (Id, UserId, StaffCode, FullName, DepartmentId, Phone, Email, HireDate, IsActive, CreatedAtUtc)
    VALUES (@NewAdminStaffId, @NewAdminId, 'ADM002', N'Quản trị viên 02', @OpdDeptId, '0908111002', 'admin2@erm.local', CAST('2023-01-10' AS DATE), 1, @NowUtc);

    PRINT 'Created admin2 account successfully.';
END
ELSE
BEGIN
    PRINT 'admin2 account already exists.';
END
GO
