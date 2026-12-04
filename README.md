# WearCycle

**A student-to-student clothing marketplace for Boston College, built in SwiftUI.**

WearCycle lets verified BC students buy, rent, and sell clothing and dorm items, styled after [WearCycle.com](https://www.wearcycle.co).
Students can browse and filter listings, chat and negotiate with sellers, and then meet at a pickup spot shown on a map of campus.
A 4-digit pickup code is sent for security, the buyer pays the seller directly (using Venmo or cash), and and buyers can rate sellers after transactions.

## Demo video (60 seconds)

[![Watch the WearCycle demo](https://img.youtube.com/vi/P4-HdMUy8p0/hqdefault.jpg)](https://youtu.be/P4-HdMUy8p0)

## Features

- **BC-only accounts:** sign up with a @bc.edu email, verified by an emailed link
- **Browse:** Women / Men / Dorm, categories (New In, Going Out, Game Day, Tops, Denim…), quick filters, search, and a full Filters list
- **Sell or rent:** post listings with up to 5 photos, edit, delete, or mark sold from Your Closet
- **Favorites and Following:** save items and follow sellers
- **Messages and offers:** chat live with sellers, send/ accept/ decline offers
- **Bag and orders:** request items, seller accepts and picks a campus pickup place and time on a map, buyer shows a 4-digit pickup code, seller confirms; rentals can be marked returned
- **Pay at pickup:** seller's Venmo username shown on accepted orders (no in-app payments)
- **Reviews:** buyers rate sellers after pickup; ratings show on listings
- **Support pages:** how it works, pickup safety, seller guidelines, FAQ, contact
- Full CRUD on istings, favorites, follows, bag items, orders, chats, messages, offers, reviews, and profiles

## Technologies used

- Swift and SwiftUI
- Firebase Authentication (email/password with email verification)
- Cloud Firestore & Cloud Storage for Firebase
- PhotosPicker
- MapKit (for pickup spots)
- Custom fonts (Bodoni Moda, Libre Baskerville, Kalam) and asset-catalog colors to match WearCycle.com
- async / await, Codable, enums, `@Binding`, Swift Concurrency
- Claude 

## Running the project

1. Clone the repo and open `WearCycle.xcodeproj` in Xcode 26.
2. `GoogleService-Info.plist` is **not** in this repo (it's listed in `.gitignore`). Create a Firebase project, register an iOS app with this project's Bundle Identifier, and add your own `GoogleService-Info.plist` to the WearCycle folder.
3. In the Firebase console, turn on Email/Password sign-in, create a Firestore database and Cloud Storage bucket, and publish the Security Rules.
4. Build and run. Sign up with a @bc.edu email.

## Contact

Sofia Tamayo
- LinkedIn: [https://www.linkedin.com/in/sofia-tamayo-342939352/](https://www.linkedin.com/in/sofia-tamayo-342939352/)
- Email: tamay@bc.edu
