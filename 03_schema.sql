USE QuanLyQuanBiA;
GO

CREATE OR ALTER VIEW vw_TrangThaiBanChiTiet AS
SELECT
    b.MaBan,
    b.TenBan,
    kv.TenKhuVuc,
    lb.TenLoaiBan,
    lb.DonGiaGio,
    b.TrangThai
FROM BanBiA b
JOIN KhuVuc kv ON b.MaKhuVuc = kv.MaKhuVuc
JOIN LoaiBan lb ON b.MaLoaiBan = lb.MaLoaiBan;
GO

CREATE OR ALTER FUNCTION fn_TinhTienGio (
    @GioBatDau DATETIME,
    @GioKetThuc DATETIME,
    @DonGiaGio DECIMAL(12,2)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @SoPhut INT = DATEDIFF(MINUTE, @GioBatDau, @GioKetThuc);
    IF @SoPhut < 0 SET @SoPhut = 0;

    -- Làm tròn lên theo từng block 15 phút (tối thiểu 15 phút nếu đã mở bàn)
    DECLARE @Block15Phut INT = CEILING(@SoPhut / 15.0);
    IF @Block15Phut = 0 SET @Block15Phut = 1;

    RETURN CAST((@Block15Phut * 15.0 / 60.0) * @DonGiaGio AS DECIMAL(12,2));
END;
GO

CREATE OR ALTER TRIGGER trg_CapNhatTrangThaiBan_KhiMoPhien
ON PhienChoi
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE b
    SET b.TrangThai = N'DangChoi'
    FROM BanBiA b
    JOIN inserted i ON b.MaBan = i.MaBan
    WHERE i.TrangThai = N'DangChoi';
END;
GO

CREATE OR ALTER TRIGGER trg_CapNhatTienDichVu
ON ChiTietDichVu
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH PhienAnhHuong AS (
        SELECT MaPhien FROM inserted
        UNION
        SELECT MaPhien FROM deleted
    )
    UPDATE p
    SET
        p.TienDichVu = ISNULL((
            SELECT SUM(ct.ThanhTien)
            FROM ChiTietDichVu ct
            WHERE ct.MaPhien = p.MaPhien
        ), 0),
        p.TongTien = p.TienGio + ISNULL((
            SELECT SUM(ct.ThanhTien)
            FROM ChiTietDichVu ct
            WHERE ct.MaPhien = p.MaPhien
        ), 0)
    FROM PhienChoi p
    JOIN PhienAnhHuong pah ON p.MaPhien = pah.MaPhien;
END;
GO

CREATE OR ALTER PROCEDURE sp_MoBan
    @MaBan INT,
    @MaNhanVien INT,
    @MaKhachHang INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM BanBiA WHERE MaBan = @MaBan)
    BEGIN
        RAISERROR(N'Bàn không tồn tại.', 16, 1);
        RETURN;
    END

    IF EXISTS (SELECT 1 FROM BanBiA WHERE MaBan = @MaBan AND TrangThai <> N'Trong')
    BEGIN
        RAISERROR(N'Bàn hiện không trống (đang chơi hoặc bảo trì).', 16, 1);
        RETURN;
    END

    INSERT INTO PhienChoi (MaBan, MaKhachHang, MaNhanVien, GioBatDau, TrangThai)
    VALUES (@MaBan, @MaKhachHang, @MaNhanVien, GETDATE(), N'DangChoi');

    SELECT SCOPE_IDENTITY() AS MaPhienMoi;
END;
GO

CREATE OR ALTER PROCEDURE sp_ThanhToanBan
    @MaPhien INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;

        DECLARE @MaBan INT, @MaKhachHang INT, @GioBatDau DATETIME, @DonGiaGio DECIMAL(12,2), @TienDichVu DECIMAL(12,2);
        DECLARE @GioKetThuc DATETIME = GETDATE();

        SELECT
            @MaBan = p.MaBan,
            @MaKhachHang = p.MaKhachHang,
            @GioBatDau = p.GioBatDau,
            @DonGiaGio = lb.DonGiaGio,
            @TienDichVu = p.TienDichVu
        FROM PhienChoi p
        JOIN BanBiA b ON p.MaBan = b.MaBan
        JOIN LoaiBan lb ON b.MaLoaiBan = lb.MaLoaiBan
        WHERE p.MaPhien = @MaPhien AND p.TrangThai = N'DangChoi';

        IF @MaBan IS NULL
        BEGIN
            RAISERROR(N'Không tìm thấy phiên chơi đang mở với mã này.', 16, 1);
            ROLLBACK TRAN;
            RETURN;
        END

        DECLARE @TienGio DECIMAL(12,2) = dbo.fn_TinhTienGio(@GioBatDau, @GioKetThuc, @DonGiaGio);
        DECLARE @TongTien DECIMAL(12,2) = @TienGio + @TienDichVu;

        UPDATE PhienChoi
        SET
            GioKetThuc = @GioKetThuc,
            TienGio = @TienGio,
            TongTien = @TongTien,
            TrangThai = N'DaThanhToan'
        WHERE MaPhien = @MaPhien;

        UPDATE BanBiA
        SET TrangThai = N'Trong'
        WHERE MaBan = @MaBan;

        IF @MaKhachHang IS NOT NULL
        BEGIN
            UPDATE KhachHang
            SET DiemTichLuy = DiemTichLuy + CAST(@TongTien / 50000 AS INT)
            WHERE MaKhachHang = @MaKhachHang;
        END

        COMMIT TRAN;

        SELECT @MaPhien AS MaPhien, @TienGio AS TienGio, @TienDichVu AS TienDichVu, @TongTien AS TongTien;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRAN;
        THROW;
    END CATCH
END;
GO