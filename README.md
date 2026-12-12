# Amor em Pedaços: Inventory & Staff Admin (macOS, SwiftUI)

A native macOS admin app for a small bakery: it tracks product stock by sector and distributor, manages staff accounts and roles, and logs every stock change with who made it.

It is a native rewrite of an earlier Python/Tkinter version of the same tool.

## Features

**Login and roles**
- Login screen; the role (for example Admin) controls what each user can see
- Only admins can open user management

**Products**
- Add, edit and remove products with price, amount, sector and distributor
- Quick +/- stock adjustment with a stepper
- Search by product, amount, price, distributor or sector

**Change log**
- Every stock change is recorded as "user changed product from X to Y" with a timestamp
- The dashboard shows the most recent changes

**Users**
- Add, edit and remove staff, with first/last name, username, role and salary
- Manage the lists of roles, sectors and distributors from small sheet dialogs

**Other**
- Export a product list to PDF
- Dark mode toggle

## Architecture

```
amor_em_pedacos/
├── amor_em_pedacosApp.swift   app entry point
├── DatabaseManager.swift      SQLite.swift data layer: creates tables, all queries (singleton)
├── Models.swift               User, Product, Role, Sector, Distributor, ChangeLog
├── ViewModels.swift           ObservableObject view models (Combine)
└── Views/                     Login, Dashboard, AdminPanel, ManageProducts, ManageUsers, forms and sheets
```

Data lives in a local SQLite database with the tables users, products, roles, sectors, distributors and change_logs.

## Tech stack

Swift, SwiftUI, Combine, [SQLite.swift](https://github.com/stephencelis/SQLite.swift) (Swift Package Manager), macOS 12.7+, Xcode.

## Building

1. Open `amor_em_pedacos.xcodeproj` in Xcode.
2. Let Swift Package Manager resolve SQLite.swift.
3. Build and run the `amor_em_pedacos` scheme on "My Mac".

On first launch the app creates its tables and a default admin account (see `DatabaseManager.swift`).

## Known limitations / next steps

- Passwords are stored as plain text, and there's a hard-coded default admin password. They should be hashed (CryptoKit, salted) and the admin should set a password on first run.
- There are no automated tests yet.
