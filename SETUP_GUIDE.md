# 🏥 MediVault Pharma — Complete Setup Guide

---

## 📋 WHAT YOU'LL HAVE

A full pharmacy e-commerce website with:
- ✅ Beautiful blue-themed UI (8 pages)
- ✅ Real OTP email verification via Gmail
- ✅ JWT authentication (register → OTP → login)
- ✅ Product catalog with filtering & search
- ✅ Live shopping cart (localStorage + backend sync)
- ✅ Spring Boot REST API (Java 17)
- ✅ MySQL database with auto-seeded products

---

## 🛠️ STEP 1 — INSTALL THESE TOOLS FIRST

### 1.1 Java 17 (JDK)
Download from: https://adoptium.net/temurin/releases/?version=17
- Choose: **JDK 17**, your OS, Installer (.msi for Windows)
- Install and follow the wizard
- Verify: open Command Prompt → type `java -version`
  - Should show: `openjdk version "17.x.x"`

### 1.2 Apache Maven
Download from: https://maven.apache.org/download.cgi
- Download: **apache-maven-3.9.x-bin.zip**
- Extract to `C:\maven` (Windows) or `/opt/maven` (Mac/Linux)
- **Windows**: Add `C:\maven\bin` to System PATH
  - Search "Environment Variables" → System Variables → Path → New → `C:\maven\bin`
- Verify: `mvn -version`

### 1.3 MySQL 8.0
Download from: https://dev.mysql.com/downloads/installer/
- Choose: **MySQL Installer** → Full
- Install MySQL Server 8.0 + MySQL Workbench
- During setup: set root password (remember this!)
- Verify: open MySQL Workbench → connect with root

### 1.4 VS Code (for frontend)
Download from: https://code.visualstudio.com/
- Install extension: **Live Server** (by Ritwick Dey)
  - Extensions panel (Ctrl+Shift+X) → search "Live Server" → Install

### 1.5 IntelliJ IDEA (for backend) — Recommended
Download from: https://www.jetbrains.com/idea/download/
- Community Edition is FREE and sufficient
- OR use VS Code with Java Extension Pack

---

## 🗄️ STEP 2 — SET UP MYSQL DATABASE

### 2.1 Open MySQL Workbench
Connect to your local MySQL server with root credentials.

### 2.2 Run the schema
1. Open a new Query tab
2. Open the file: `medivault-pharma/schema.sql`
3. Press **⚡ Execute All** (or Ctrl+Shift+Enter)
4. You should see: `Schema created successfully!`

### 2.3 Verify tables
```sql
USE medivault_db;
SHOW TABLES;
```
Expected output:
```
cart_items
order_items
orders
otp_records
products
users
```

---

## 📧 STEP 3 — CONFIGURE GMAIL FOR OTP EMAILS

This is the most important step for real OTP delivery.

### 3.1 Enable 2-Factor Authentication
1. Go to: https://myaccount.google.com/security
2. Click **2-Step Verification** → Turn it ON
3. Complete the setup

### 3.2 Create App Password
1. Go to: https://myaccount.google.com/apppasswords
2. Select app: **Mail**
3. Select device: **Windows Computer** (or your OS)
4. Click **Generate**
5. Copy the 16-character password (e.g., `abcd efgh ijkl mnop`)
   - Remove spaces: `abcdefghijklmnop`
auhgwxtxpyndtjpg
### 3.3 Update application.properties
Open: `backend/src/main/resources/application.properties`

Change these two lines:
```properties
spring.mail.username=YOUR_GMAIL@gmail.com
spring.mail.password=abcdefghijklmnop
```

---

## ⚙️ STEP 4 — CONFIGURE THE BACKEND

Open: `backend/src/main/resources/application.properties`

```properties
# ===== DATABASE — UPDATE THESE =====
spring.datasource.url=jdbc:mysql://localhost:3306/medivault_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
spring.datasource.username=root
spring.datasource.password=YOUR_MYSQL_ROOT_PASSWORD   # ← CHANGE THIS

# ===== GMAIL — UPDATE THESE =====
spring.mail.username=your_gmail@gmail.com              # ← CHANGE THIS
spring.mail.password=your_16_char_app_password         # ← CHANGE THIS
```

---

## 🚀 STEP 5 — RUN THE BACKEND

### Option A: Using IntelliJ IDEA
1. Open IntelliJ → **File → Open** → select the `backend/` folder
2. Wait for Maven to download dependencies (~2 minutes first time)
3. Find `MediVaultApplication.java` in the project tree
4. Click the ▶ green Run button
5. Wait for: `Started MediVaultApplication in X.XXX seconds`

### Option B: Using Command Line (Maven)
```bash
cd medivault-pharma/backend
mvn clean install
mvn spring-boot:run
```

### ✅ Backend is running when you see:
```
  .   ____          _            __ _ _
 /\\ / ___'_ __ _ _(_)_ __  __ _ \ \ \ \
( ( )\___ | '_ | '_| | '_ \/ _` | \ \ \ \
...
Started MediVaultApplication in 4.532 seconds (JVM running for 5.1)
```

### Test the API:
Open browser → http://localhost:8080/api/health
Should show: `{"status":"UP","service":"MediVault Pharma API"}`

---

## 🌐 STEP 6 — RUN THE FRONTEND

### Using VS Code + Live Server
1. Open VS Code → **File → Open Folder** → select `frontend/` folder
2. Right-click on `index.html` → **Open with Live Server**
3. Browser opens at: `http://127.0.0.1:5500/index.html`

### Using simple Python server (alternative)
```bash
cd medivault-pharma/frontend
python -m http.server 5500
```
Then open: http://localhost:5500

---

## 🔐 STEP 7 — TEST THE AUTHENTICATION FLOW

### Register a new account:
1. Click **Login** button in navbar
2. Click **Create one** link
3. Fill in: Name, Email (your real Gmail), Password
4. Click **Send OTP to Email**
5. Check your Gmail inbox (also check Spam!)
6. Enter the 6-digit OTP in the boxes
7. Click **Verify & Create Account**
8. You'll be logged in automatically ✅

### Test Login:
1. Click **Login**
2. Enter email + password
3. You're in! ✅

### Test Forgot Password:
1. Click **Forgot password?** link
2. Enter your email → OTP sent
3. Enter OTP + new password → Done ✅

---

## 📁 PROJECT STRUCTURE

```
medivault-pharma/
│
├── frontend/                    ← Open with Live Server
│   ├── index.html               ← Home page
│   ├── shop.html                ← Product listing
│   ├── cart.html                ← Shopping cart
│   ├── about.html               ← About page
│   ├── contact.html             ← Contact form
│   ├── blog.html                ← Blog listing
│   ├── css/
│   │   └── main.css             ← All styles (blue theme)
│   └── js/
│       └── main.js              ← Cart, Auth, Toast, API
│
├── backend/                     ← Spring Boot app
│   ├── pom.xml                  ← Maven dependencies
│   └── src/main/java/com/medivault/
│       ├── MediVaultApplication.java
│       ├── controller/          ← REST endpoints
│       │   ├── AuthController.java
│       │   ├── ProductController.java
│       │   └── CartController.java
│       ├── service/             ← Business logic
│       │   ├── AuthService.java
│       │   ├── EmailService.java
│       │   ├── OtpService.java
│       │   ├── ProductService.java
│       │   └── CartService.java
│       ├── model/               ← JPA entities
│       │   ├── User.java
│       │   ├── Product.java
│       │   ├── OtpRecord.java
│       │   └── CartItem.java
│       ├── repository/          ← Spring Data JPA
│       ├── dto/                 ← Request/Response objects
│       ├── security/            ← JWT filter + util
│       └── config/              ← Security + CORS + DataSeeder
│
└── schema.sql                   ← Run this in MySQL first
```

---

## 🌐 API ENDPOINTS REFERENCE

### Authentication
| Method | URL                        | Body                              | Auth |
|--------|----------------------------|-----------------------------------|------|
| POST   | /api/auth/send-otp         | {name, email, password}           | No   |
| POST   | /api/auth/verify-otp       | {email, otp}                      | No   |
| POST   | /api/auth/login            | {email, password}                 | No   |
| POST   | /api/auth/forgot-password  | {email}                           | No   |
| POST   | /api/auth/reset-password   | {email, otp, newPassword}         | No   |
| POST   | /api/auth/resend-otp       | {email}                           | No   |

### Products
| Method | URL                        | Query Params         | Auth |
|--------|----------------------------|----------------------|------|
| GET    | /api/products              | ?category=&search=   | No   |
| GET    | /api/products/featured     | —                    | No   |
| GET    | /api/products/{id}         | —                    | No   |

### Cart
| Method | URL                        | Body / Params        | Auth     |
|--------|----------------------------|----------------------|----------|
| GET    | /api/cart                  | —                    | Required |
| POST   | /api/cart                  | {productId, qty}     | Required |
| PUT    | /api/cart/{productId}      | {quantity}           | Required |
| DELETE | /api/cart/{productId}      | —                    | Required |
| DELETE | /api/cart                  | —                    | Required |

---

## 🔧 COMMON ISSUES & FIXES

### "Connection refused" on backend
→ Make sure MySQL is running (check Services in Windows)
→ Check DB password in application.properties

### OTP email not received
→ Check spam/junk folder
→ Make sure 2FA is enabled on Gmail
→ Use App Password, NOT your regular Gmail password
→ Check the mail username in application.properties

### CORS error in browser console
→ Make sure backend is running on port 8080
→ Check cors.allowed-origins includes your frontend URL
→ Add http://127.0.0.1:5500 to cors.allowed-origins

### Maven download slow/failing
→ First build downloads ~50MB of dependencies, be patient
→ Check internet connection
→ Try: `mvn clean install -U` to force update

### Port 8080 already in use
→ Change `server.port=8081` in application.properties
→ Update `const API_BASE = 'http://localhost:8081/api'` in main.js

---

## 🎨 CUSTOMIZATION

### Change company name
Search & replace `MediVault` with your company name in all HTML files.

### Change colors
Edit `frontend/css/main.css` → update `:root` CSS variables.

### Add products via API (admin)
Use Postman or curl:
```bash
curl -X POST http://localhost:8080/api/products \
  -H "Authorization: Bearer YOUR_ADMIN_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"name":"Product Name","category":"vitamins","price":299,"stock":100}'
```

### Change OTP expiry
Edit `application.properties`:
```properties
otp.expiry.minutes=15
```

---

## ✅ EVERYTHING IS WORKING WHEN:

- [ ] http://localhost:8080/api/health → `{"status":"UP"}`
- [ ] http://localhost:8080/api/products → Shows 18 seeded products
- [ ] http://127.0.0.1:5500/index.html → Beautiful home page loads
- [ ] Register with your Gmail → OTP email received
- [ ] OTP verified → Auto logged in, welcome email received
- [ ] Add products to cart → Cart badge updates
- [ ] Login/Logout → Works correctly

---

*MediVault Pharma — Built with Spring Boot 3.2, Java 17, MySQL 8.0*
