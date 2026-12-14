USE QuanLyQuanBiA;
GO

INSERT INTO KhuVuc (TenKhuVuc, MoTa) VALUES
(N'Tầng 1 - Thường', N'Khu vực bàn phổ thông thoáng mát'),
(N'Tầng 2 - VIP', N'Khu vực phòng riêng, điều hòa độc lập');
GO

INSERT INTO LoaiBan (TenLoaiBan, DonGiaGio) VALUES
(N'Bàn Pool (Lỗ)', 60000),
(N'Bàn Libre / Carom', 50000),
(N'Bàn VIP', 90000);
GO

INSERT INTO BanBiA (TenBan, MaKhuVuc, MaLoaiBan, TrangThai) VALUES
(N'Bàn 01', 1, 1, N'Trong'),
(N'Bàn 02', 1, 1, N'Trong'),
(N'Bàn 03', 1, 2, N'Trong'),
(N'Bàn 04', 1, 2, N'BaoTri'),
(N'VIP 01', 2, 3, N'Trong'),
(N'VIP 02', 2, 3, N'Trong');
GO

INSERT INTO KhachHang (HoTen, SoDienThoai, DiemTichLuy) VALUES
(N'Nguyễn Văn An', '0901234561', 25),
(N'Trần Thị Bình', '0901234562', 40),
(N'Lê Minh Cường', '0901234563', 10);
GO

INSERT INTO NhanVien (HoTen, ChucVu, SoDienThoai, TrangThaiHoatDong) VALUES
(N'Phạm Quốc Đạt', N'Thu ngân', '0912345671', 1),
(N'Hoàng Thu Hà', N'Phục vụ', '0912345672', 1);
GO

INSERT INTO DichVu (TenDichVu, DonGia, SoLuongTon) VALUES
(N'Nước suối', 10000, 100),
(N'Coca Cola', 15000, 80),
(N'Bò húc', 20000, 60),
(N'Hướng dương', 15000, 50),
(N'Mì trứng', 30000, 40);
GO

INSERT INTO PhienChoi (MaBan, MaKhachHang, MaNhanVien, GioBatDau, GioKetThuc, TienGio, TienDichVu, TongTien, TrangThai) VALUES
(1, 1, 1, DATEADD(HOUR, -3, GETDATE()), DATEADD(HOUR, -1, GETDATE()), 120000, 35000, 155000, N'DaThanhToan'),
(5, 2, 1, DATEADD(HOUR, -4, GETDATE()), DATEADD(HOUR, -2, GETDATE()), 180000, 60000, 240000, N'DaThanhToan');
GO

INSERT INTO ChiTietDichVu (MaPhien, MaDichVu, SoLuong, DonGiaLucBan) VALUES
(1, 2, 1, 15000),
(1, 3, 1, 20000),
(2, 5, 2, 30000);
GO