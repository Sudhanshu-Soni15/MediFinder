# MediFinder

**MediFinder** is a web-based medicine search and price-comparison application that helps users find medicines listed by nearby pharmacies, compare availability and prices, and place orders for pickup or home delivery.

The project is built as a Java web application using **JSP, Servlets, JDBC and PostgreSQL**. It was developed as an academic/portfolio project to demonstrate full-stack web development, database connectivity, authentication, location-based search and basic order management.

> **Project scope:** MediFinder is an academic portfolio project. It is not a live pharmacy service and must not be used for medical diagnosis, prescribing, or real medicine purchases.

## Features

### User
- Register and log in using the application’s local account flow.
- Sign in with Google.
- Search the medicine listings.
- Compare medicine prices across pharmacies.
- Filter or sort listings using availability, price and distance options supported by the application.
- View pharmacy information and medicine listing details.
- Add medicines to a cart. The current order flow restricts a cart/order to one pharmacy.
- Place orders for pharmacy pickup or home delivery using cash on delivery (COD).
- View order history and order status.

### Pharmacy
- Register and log in through the pharmacy account flow.
- Provide pharmacy details and location.
- Add, edit and remove medicine listings.
- Manage listing prices and available stock.
- View incoming orders and update their status through the pharmacy dashboard.

### Admin
- Access the basic administration panel.
- View and manage platform records supported by the current admin panel.

## Technology Stack

| Layer | Technologies |
|---|---|
| Frontend | HTML, Tailwind CSS, JavaScript, JSP |
| Backend | Java Servlets |
| Database access | JDBC |
| Database | PostgreSQL |
| Application server | Apache Tomcat 9 |
| Authentication | Local login and Google Sign-In |
| Location services | Browser geolocation and OpenStreetMap Nominatim (where configured) |

## Application Architecture

The application follows a simple JSP–Servlet–DAO structure:

```text
Browser
   |
   v
JSP pages + HTML + Tailwind CSS + JavaScript
   |
   v
Java Servlets
   |
   v
DAO classes (JDBC)
   |
   v
PostgreSQL database
```

- **JSP pages** render the user interface.
- **Servlets** handle incoming requests and coordinate application operations.
- **DAO classes** run database queries using JDBC.
- **PostgreSQL** stores user, pharmacy, medicine-listing, cart and order information.

## Main Application Areas

- `home.jsp` – application landing page.
- `search.jsp` – medicine search and results interface.
- `medicine_details.jsp` – medicine information and pharmacy comparison.
- `cart.jsp` – shopping cart and checkout flow.
- `my_orders.jsp` – customer order history.
- `pharmacy_dashboard.jsp` – pharmacy inventory and dashboard.
- `pharmacy_orders.jsp` – pharmacy order management.
- `admin_panel.jsp` – basic administration interface.
- `includes/` – reusable page sections such as navigation, footer and home-page sections.
- `js/` – client-side JavaScript.
- `WEB-INF/web.xml` – web application configuration.
- `WEB-INF/classes/com/medifinder/` – Java DAO, model, servlet and utility classes.
- `WEB-INF/lib/` – application libraries, including the JDBC driver where bundled.

## Demo Credentials

The following dedicated accounts are intended for exploring MediFinder (register them first via the application's signup pages if they do not exist yet in your local database):

| Role | Email | Password | What you can explore |
|---|---|---|---|
| **Customer Demo** | `demo.customer@example.com` | `DemoCustomer@123` | Search medicines by name/brand/salt, compare nearby pharmacy prices and stock, save location, add items from one pharmacy to cart, place Pickup/COD orders, and view `My Orders`. |
| **Pharmacy Demo** | `demo.pharmacy@example.com` | `DemoPharmacy@123` | Manage the pharmacy dashboard, select medicines from the shared catalogue, set per-pack prices and stock, and review/update incoming customer orders. |

> **Notice:** These are shared demonstration accounts. Please do not enter personal information. Changes made to demo data may be visible to other visitors. Admin credentials are not published here.

## Run Locally

### Prerequisites

- A compatible Java JDK.
- PostgreSQL.
- Apache Tomcat 9.
- A browser.
- The PostgreSQL JDBC driver (the project may already include it under `WEB-INF/lib`).

### 1. Clone the repository

```bash
git clone https://github.com/Sudhanshu-Soni15/MediFinder.git
cd MediFinder
```

### 2. Create the PostgreSQL database

Create a database named `medifinder_db` in PostgreSQL. Prepare the tables and sample records required by the application using your local SQL setup.

**Important:** Do not import or commit a database dump containing real personal information, plaintext passwords, or private credentials. Use a cleaned demo dataset with test accounts and non-sensitive sample records.

### 3. Configure the database connection

The database connection utility is located at:

```text
WEB-INF/classes/com/medifinder/util/DBConnection.java
```

Configure the JDBC URL, database name, username and password for your local PostgreSQL instance. Before pushing code to a public repository, remove hard-coded credentials and keep local secrets outside version control (for example, in environment variables or a local configuration file excluded by `.gitignore`).

### 4. Configure Google Sign-In

To test Google Sign-In locally, configure the Google OAuth client settings used by the application. Add the local application origin and the required redirect/callback URL to the OAuth client's authorised settings. Use your own client configuration; do not publish private client secrets.

### 5. Deploy to Tomcat 9

This repository is currently organised as a traditional Tomcat web application rather than a Maven/Gradle project.

1. Place the application in Tomcat's `webapps` directory under the context folder `MediFinder`, or package it as `MediFinder.war` using your existing deployment workflow.
2. Start the Tomcat server.
3. Open the application in your browser:

```text
http://localhost:8080/MediFinder/home.jsp
```

The exact URL or deployment steps may need adjustment depending on your local Tomcat installation and project configuration.

## Database Notes

The current application primarily uses these tables:

- `users`
- `pharmacies`
- `medicines`
- `mf_cart_items`
- `mf_orders`
- `mf_order_items`

The SQL export used during development also contains additional/legacy tables. Refer to the DAO classes to identify which tables are used by the current application flow before changing the schema.

## Screenshots

Screenshots of the home page, medicine search, medicine details, pharmacy dashboard and order flow can be added here as the project UI is finalised.

<!-- Example once screenshots are committed:
![MediFinder home page](docs/screenshots/home.png)
![Medicine details](docs/screenshots/medicine-details.png)
-->

## Current Scope and Limitations

- Payment is demonstrated using COD; an online payment gateway is not included.
- The application uses sample/demo medicine and pharmacy data.
- Medicine information should be verified against reliable product documentation before any real-world use.
- The project is intended for demonstration and learning, not production pharmacy operations.

## Possible Future Improvements

- A shared medicine catalogue with consistent product information and images.
- Improved medicine-detail content and pharmacy comparison UI.
- Stronger authentication and role-based access protection.
- More comprehensive validation and automated tests.
- Deployment configuration and a hosted demo link.

## Author

Developed as an academic portfolio project.
