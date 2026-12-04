//
//  OrderDetailView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import MapKit
import FirebaseAuth
import FirebaseFirestore

struct OrderDetailView: View {
    let startingOrder: Order
    let isSeller: Bool
    @FirestoreQuery(collectionPath: CollectionName.orders.rawValue, predicates: [.isEqualTo("buyerUID", Auth.auth().currentUser?.uid ?? "")]) private var orders: [Order]
    @FirestoreQuery(collectionPath: CollectionName.reviews.rawValue, predicates: [.isEqualTo("reviewerUID", Auth.auth().currentUser?.uid ?? "")]) private var myReviews: [Review]
    @State private var chosenSpot = PickupSpot.oNeillLibrary
    @State private var chosenDate = Date().addingTimeInterval(24 * 60 * 60)
    @State private var typedCode = ""
    @State private var sellerVenmo = ""
    @State private var cameraPosition: MapCameraPosition = .automatic
    @State private var alertIsPresented = false
    @State private var alertMessage = ""
    @State private var chosenStars = 0
    @State private var reviewComment = ""

    var order: Order {
        return orders.first { $0.id == startingOrder.id } ?? startingOrder
    }

    var myReview: Review? {
        return myReviews.first { $0.orderID == order.id }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 12) {
                    AsyncImage(url: URL(string: order.listingImageURL)) { image in
                        image
                            .resizable()
                            .scaledToFit()
                    } placeholder: {
                        ProgressView()
                    }
                    .frame(width: 80, height: 100)
                    .clipShape(.rect(cornerRadius: 12))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(order.listingTitle)
                            .font(FontName.baskervilleBold.size(18, relativeTo: .headline))
                            .foregroundStyle(Color(.ink))
                        Text(order.priceText)
                            .foregroundStyle(Color(.muted))
                        Text(order.status.label)
                            .bold()
                            .foregroundStyle(Color(.maroon))
                    }
                }

                Text(isSeller ? "Buyer: \(order.buyerName)" : "Seller: \(order.sellerName)")
                    .font(FontName.kalam.size(17, relativeTo: .body))
                    .foregroundStyle(Color(.ink))

                if isSeller && order.status == .requested {
                    Text("Choose a pickup")
                        .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                    HStack {
                        Text("Spot")
                        Spacer()
                        Picker("Spot", selection: $chosenSpot) {
                            ForEach(PickupSpot.allCases, id: \.self) { spot in
                                Text(spot.rawValue)
                                    .tag(spot)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                    DatePicker("When", selection: $chosenDate, in: Date()...)
                    HStack {
                        Button("Accept") {
                            acceptOrder()
                        }
                        .buttonStyle(.glassProminent)
                        .tint(Color(.maroon))

                        Button("Decline") {
                            updateStatus(.declined)
                        }
                        .buttonStyle(.glassProminent)
                        .tint(Color(.muted))
                    }
                }

                if let spot = order.pickupSpot, order.status == .accepted || order.status == .pickedUp {
                    Text("Pickup")
                        .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                    Text(spot.rawValue)
                        .bold()
                    if let pickupDate = order.pickupDate {
                        Text(pickupDate.formatted(date: .abbreviated, time: .shortened))
                            .foregroundStyle(Color(.muted))
                    }
                    Map(position: $cameraPosition) {
                        Marker(spot.rawValue, coordinate: spot.coordinate)
                    }
                    .frame(height: 200)
                    .clipShape(.rect(cornerRadius: 12))
                    Text("Pay \(order.sellerName) directly at pickup (Venmo or cash).")
                        .font(.footnote)
                        .foregroundStyle(Color(.maroon))
                }

                if !isSeller && order.status == .accepted {
                    VStack(spacing: 4) {
                        Text("Your pickup code")
                            .font(.caption)
                            .bold()
                            .foregroundStyle(Color(.muted))
                        Text(order.pickupCode)
                            .font(FontName.bodoniBold.size(48, relativeTo: .largeTitle))
                            .foregroundStyle(Color(.maroon))
                        Text("Show this to the seller when you meet. Don't share it before then.")
                            .font(.caption)
                            .foregroundStyle(Color(.muted))
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.petal))
                    .clipShape(.rect(cornerRadius: 12))

                    if !sellerVenmo.isEmpty, let venmoURL = URL(string: "https://venmo.com/u/\(sellerVenmo)") {
                        HStack {
                            Text("Venmo: @\(sellerVenmo)")
                            Spacer()
                            Link("Open Venmo", destination: venmoURL)
                                .tint(Color(.maroon))
                        }
                    }

                    Button("Cancel order", systemImage: "xmark") {
                        updateStatus(.cancelled)
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color(.muted))
                }

                if isSeller && order.status == .accepted {
                    Text("Confirm pickup")
                        .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                    TextField("4-digit code from the buyer", text: $typedCode)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    Button("Confirm pickup", systemImage: "checkmark.seal") {
                        confirmPickup()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color(.maroon))
                    .disabled(typedCode.count != 4)
                }

                if isSeller && order.kind == .rent && order.status == .pickedUp {
                    Button("Mark returned", systemImage: "arrow.uturn.backward") {
                        markReturned()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color(.maroon))
                }

                if !isSeller && (order.status == .pickedUp || order.status == .returned) {
                    Text("Rate \(order.sellerName)")
                        .font(FontName.baskervilleBold.size(17, relativeTo: .headline))
                    HStack {
                        ForEach(1...5, id: \.self) { number in
                            Button("\(number) stars", systemImage: number <= chosenStars ? "star.fill" : "star") {
                                chosenStars = number
                            }
                            .labelStyle(.iconOnly)
                            .font(.title2)
                            .foregroundStyle(Color(.gold))
                        }
                    }
                    TextField("Comment (optional)", text: $reviewComment, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                    HStack {
                        Button(myReview == nil ? "Submit review" : "Update review") {
                            saveReview()
                        }
                        .buttonStyle(.glassProminent)
                        .tint(Color(.maroon))
                        .disabled(chosenStars == 0)

                        if myReview != nil {
                            Button("Delete review", systemImage: "trash") {
                                deleteReview()
                            }
                            .buttonStyle(.glassProminent)
                            .tint(Color(.muted))
                        }
                    }
                }
            }
            .padding()
        }
        .font(FontName.baskerville.size(16, relativeTo: .body))
        .background(Color(.paper))
        .navigationTitle("Order")
        .navigationBarTitleDisplayMode(.inline)
        .alert(alertMessage, isPresented: $alertIsPresented) {
            Button("OK") { }
        }
        .onChange(of: myReview?.stars) {
            if let myReview {
                chosenStars = myReview.stars
                reviewComment = myReview.comment
            }
        }
        .task {
            if isSeller {
                $orders.predicates = [.isEqualTo("sellerUID", Auth.auth().currentUser?.uid ?? "")]
            } else {
                loadSellerVenmo()
            }
        }
    }

    func saveOrder(_ updatedOrder: Order) {
        guard let id = updatedOrder.id else {
            print("😡 ERROR: Tried to update an order that has no id.")
            return
        }
        Task {
            do {
                let data = try Firestore.Encoder().encode(updatedOrder)
                try await Firestore.firestore().collection(CollectionName.orders.rawValue).document(id).setData(data)
            } catch {
                print("😡 ERROR: Could not update the order for \(updatedOrder.listingTitle). \(error.localizedDescription)")
            }
        }
    }

    func acceptOrder() {
        var updatedOrder = order
        updatedOrder.status = .accepted
        updatedOrder.pickupSpot = chosenSpot
        updatedOrder.pickupDate = chosenDate
        saveOrder(updatedOrder)
    }

    func updateStatus(_ status: OrderStatus) {
        var updatedOrder = order
        updatedOrder.status = status
        saveOrder(updatedOrder)
    }

    func confirmPickup() {
        guard typedCode == order.pickupCode else {
            alertMessage = "That code doesn't match. Ask the buyer to check the code on their screen."
            alertIsPresented = true
            return
        }
        updateStatus(.pickedUp)
        setListingSold(true)
        typedCode = ""
    }

    func markReturned() {
        updateStatus(.returned)
        setListingSold(false)
    }

    func setListingSold(_ isSold: Bool) {
        Task {
            do {
                try await Firestore.firestore().collection(CollectionName.listings.rawValue).document(order.listingID).updateData(["isSold": isSold])
            } catch {
                print("😡 ERROR: Could not update the listing \(order.listingTitle). \(error.localizedDescription)")
            }
        }
    }

    func saveReview() {
        guard let orderID = order.id, let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: Could not save a review of \(order.sellerName) because no one is signed in or the order has no id.")
            return
        }
        var review = Review()
        review.sellerUID = order.sellerUID
        review.reviewerUID = uid
        review.reviewerName = order.buyerName
        review.orderID = orderID
        review.stars = chosenStars
        review.comment = reviewComment
        Task {
            do {
                let data = try Firestore.Encoder().encode(review)
                try await Firestore.firestore().collection(CollectionName.reviews.rawValue).document(orderID).setData(data)
            } catch {
                print("😡 ERROR: Could not save the review of \(order.sellerName). \(error.localizedDescription)")
            }
        }
    }

    func deleteReview() {
        guard let orderID = order.id else {
            print("😡 ERROR: Tried to delete a review for an order that has no id.")
            return
        }
        Task {
            do {
                try await Firestore.firestore().collection(CollectionName.reviews.rawValue).document(orderID).delete()
                chosenStars = 0
                reviewComment = ""
            } catch {
                print("😡 ERROR: Could not delete the review of \(order.sellerName). \(error.localizedDescription)")
            }
        }
    }

    func loadSellerVenmo() {
        Task {
            do {
                let snapshot = try await Firestore.firestore().collection(CollectionName.users.rawValue).document(order.sellerUID).getDocument()
                let seller = try snapshot.data(as: AppUser.self)
                sellerVenmo = seller.venmoHandle ?? ""
            } catch {
                print("😡 ERROR: Could not load the Venmo name for \(order.sellerName). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        OrderDetailView(startingOrder: Order.preview, isSeller: false)
    }
}
