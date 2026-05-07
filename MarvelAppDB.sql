-- ==========================================================
-- SCRIPT TẠO DATABASE CHO ỨNG DỤNG MARVEL TRAVEL (SQL SERVER)
-- ==========================================================

CREATE DATABASE MarvelTravelDB;
GO

USE MarvelTravelDB;
GO

-- 1. Bảng Người Dùng (Users)
CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    
    -- Các định danh đăng nhập (Cho phép NULL nhưng ít nhất 1 cái phải có dữ liệu)
    Email NVARCHAR(255) NULL,
    PhoneNumber NVARCHAR(20) NULL,
    GoogleID NVARCHAR(255) NULL,
    
    -- Mật khẩu mã hoá (Có thể NULL nếu đăng nhập bằng Google)
    PasswordHash NVARCHAR(255) NULL,
    
    AvatarUrl NVARCHAR(500) NULL,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    UpdatedAt DATETIME2 DEFAULT SYSDATETIME(),
    IsActive BIT DEFAULT 1,
    
    -- Ràng buộc (Constraint) đảm bảo tài khoản phải có ít nhất 1 phương thức đăng nhập
    CONSTRAINT CHK_User_LoginMethod CHECK (
        Email IS NOT NULL OR PhoneNumber IS NOT NULL OR GoogleID IS NOT NULL
    )
);
GO

-- =========================================================================
-- Tạo Unique Index có lọc (Filtered Index) chuyên biệt cho SQL Server
-- Đảm bảo không trùng lặp, nhưng bỏ qua (ignore) các giá trị NULL
-- =========================================================================

CREATE UNIQUE NONCLUSTERED INDEX UQ_Users_Email 
ON Users(Email) WHERE Email IS NOT NULL;
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_Users_PhoneNumber 
ON Users(PhoneNumber) WHERE PhoneNumber IS NOT NULL;
GO

CREATE UNIQUE NONCLUSTERED INDEX UQ_Users_GoogleID 
ON Users(GoogleID) WHERE GoogleID IS NOT NULL;
GO
GO

-- 2. Bảng Điểm Đến (Destinations)
-- Phục vụ cho trang chủ và bản đồ
CREATE TABLE Destinations (
    DestinationID INT IDENTITY(1,1) PRIMARY KEY,
    Name NVARCHAR(255) NOT NULL,
    Description NVARCHAR(MAX) NULL,
    LocationLat DECIMAL(9, 6) NULL, -- Vĩ độ
    LocationLng DECIMAL(9, 6) NULL, -- Kinh độ
    CoverImageUrl NVARCHAR(500) NULL,
    AverageRating DECIMAL(3, 2) DEFAULT 0.0,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME()
);
GO

-- 3. Bảng Cẩm Nang Du Lịch (GuideArticles)
-- Phục vụ cho màn hình GuideScreen
CREATE TABLE GuideArticles (
    ArticleID INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(255) NOT NULL,
    Category NVARCHAR(100) NOT NULL, -- Ví dụ: 'Chuẩn bị', 'Ẩm thực', 'Mẹo vặt'
    Excerpt NVARCHAR(500) NULL,
    Content NVARCHAR(MAX) NOT NULL,
    ImageUrl NVARCHAR(500) NULL,
    ReadTimeMinutes INT DEFAULT 5,
    IconName NVARCHAR(50) NULL, -- Lưu tên icon để Flutter parse (VD: 'card_travel_rounded')
    CreatedAt DATETIME2 DEFAULT SYSDATETIME()
);
GO

-- 4. Bảng Lịch Trình (Itineraries)
-- Phục vụ màn hình ItineraryScreen & MyItinerariesScreen
CREATE TABLE Itineraries (
    ItineraryID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    Title NVARCHAR(255) NOT NULL,
    DestinationName NVARCHAR(255) NOT NULL,
    StartDate DATE NOT NULL,
    EndDate DATE NOT NULL,
    GuestCount INT DEFAULT 1,
    TravelStyle NVARCHAR(100) NULL, -- 'Khám phá', 'Nghỉ dưỡng', v.v.
    ImageUrl NVARCHAR(500) NULL,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT FK_Itineraries_Users FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE
);
GO

-- 5. Bảng Bài Viết Cộng Đồng (CommunityPosts)
-- Nơi user chia sẻ trải nghiệm
CREATE TABLE CommunityPosts (
    PostID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    Title NVARCHAR(255) NOT NULL,
    Content NVARCHAR(MAX) NOT NULL,
    Category NVARCHAR(100) NULL,
    ImageUrl NVARCHAR(500) NULL,
    LikesCount INT DEFAULT 0,
    CommentsCount INT DEFAULT 0,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT FK_CommunityPosts_Users FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE
);
GO

-- 6. Bảng Bình Luận Cộng Đồng (PostComments)
CREATE TABLE PostComments (
    CommentID INT IDENTITY(1,1) PRIMARY KEY,
    PostID INT NOT NULL,
    UserID INT NOT NULL,
    Content NVARCHAR(1000) NOT NULL,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT FK_PostComments_Posts FOREIGN KEY (PostID) REFERENCES CommunityPosts(PostID) ON DELETE CASCADE,
    CONSTRAINT FK_PostComments_Users FOREIGN KEY (UserID) REFERENCES Users(UserID) -- Không CASCADE để tránh conflict
);
GO

-- 7. Bảng Lượt Thích Bài Viết (PostLikes)
CREATE TABLE PostLikes (
    PostID INT NOT NULL,
    UserID INT NOT NULL,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    PRIMARY KEY (PostID, UserID),
    CONSTRAINT FK_PostLikes_Posts FOREIGN KEY (PostID) REFERENCES CommunityPosts(PostID) ON DELETE CASCADE,
    CONSTRAINT FK_PostLikes_Users FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- 8. Bảng Đánh Giá Điểm Đến (DestinationReviews)
CREATE TABLE DestinationReviews (
    ReviewID INT IDENTITY(1,1) PRIMARY KEY,
    DestinationID INT NOT NULL,
    UserID INT NOT NULL,
    Rating INT CHECK (Rating >= 1 AND Rating <= 5) NOT NULL,
    ReviewText NVARCHAR(1000) NULL,
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    CONSTRAINT FK_DestinationReviews_Destinations FOREIGN KEY (DestinationID) REFERENCES Destinations(DestinationID) ON DELETE CASCADE,
    CONSTRAINT FK_DestinationReviews_Users FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- 9. Bảng Mục Đã Lưu (Bookmarks)
-- Cho phép User lưu cả Điểm đến, Cẩm nang hoặc Bài viết cộng đồng
CREATE TABLE Bookmarks (
    BookmarkID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    
    -- Dùng Nullable Foreign Keys để mô phỏng Polymorphism trong SQL Relational
    DestinationID INT NULL, 
    ArticleID INT NULL,
    PostID INT NULL,
    
    CreatedAt DATETIME2 DEFAULT SYSDATETIME(),
    
    CONSTRAINT FK_Bookmarks_Users FOREIGN KEY (UserID) REFERENCES Users(UserID) ON DELETE CASCADE,
    CONSTRAINT FK_Bookmarks_Destinations FOREIGN KEY (DestinationID) REFERENCES Destinations(DestinationID),
    CONSTRAINT FK_Bookmarks_Articles FOREIGN KEY (ArticleID) REFERENCES GuideArticles(ArticleID),
    CONSTRAINT FK_Bookmarks_Posts FOREIGN KEY (PostID) REFERENCES CommunityPosts(PostID),
    
    -- Đảm bảo mỗi dòng bookmark chỉ lưu trỏ đến đúng 1 loại nội dung
    CONSTRAINT CHK_OnlyOneTarget CHECK (
        (CASE WHEN DestinationID IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN ArticleID IS NOT NULL THEN 1 ELSE 0 END +
         CASE WHEN PostID IS NOT NULL THEN 1 ELSE 0 END) = 1
    )
);
GO
