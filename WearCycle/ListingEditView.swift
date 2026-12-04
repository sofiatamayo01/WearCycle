//
//  ListingEditView.swift
//  WearCycle
//
//  Created by Sofia Tamayo on 12/3/26.
//

import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

struct ListingEditView: View {
    @State var listing: Listing
    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var isUploading = false
    @State private var newPhotoURLs: [String] = []
    @State private var removedPhotoURLs: [String] = []
    @Environment(\.dismiss) private var dismiss

    var canSave: Bool {
        let isOffered = listing.canBuy || listing.canRent
        let buyPriceIsSet = !listing.canBuy || listing.price > 0
        let rentPriceIsSet = !listing.canRent || listing.rentPrice > 0
        return !listing.title.isEmpty && !listing.imageURLs.isEmpty && isOffered && buyPriceIsSet && rentPriceIsSet && !isUploading
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Photos (up to 5)")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))

                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(listing.imageURLs, id: \.self) { imageURL in
                            VStack {
                                AsyncImage(url: URL(string: imageURL)) { image in
                                    image
                                        .resizable()
                                        .scaledToFit()
                                } placeholder: {
                                    ProgressView()
                                }
                                .frame(width: 100, height: 130)
                                .clipShape(.rect(cornerRadius: 12))

                                Button("Remove", systemImage: "xmark.circle") {
                                    removePhoto(imageURL)
                                }
                                .font(.caption)
                            }
                        }
                        if isUploading {
                            ProgressView()
                                .frame(width: 100, height: 130)
                        }
                    }
                }

                PhotosPicker("Add photos", selection: $selectedPhotos, maxSelectionCount: 5 - listing.imageURLs.count, matching: .images)
                    .disabled(listing.imageURLs.count >= 5 || isUploading)

                Text("Details")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))

                TextField("Title (e.g. Free People Babydoll Cami)", text: $listing.title)
                    .textFieldStyle(.roundedBorder)

                TextField("Brand", text: $listing.brand)
                    .textFieldStyle(.roundedBorder)

                TextField("Description", text: $listing.details, axis: .vertical)
                    .textFieldStyle(.roundedBorder)

                Picker("For", selection: $listing.audience) {
                    ForEach(Audience.allCases, id: \.self) { audience in
                        Text(audience.rawValue)
                            .tag(audience)
                    }
                }
                .pickerStyle(.segmented)

                HStack {
                    Text("Category")
                    Spacer()
                    Picker("Category", selection: $listing.category) {
                        ForEach(Category.allCases, id: \.self) { category in
                            Text(category.rawValue)
                                .tag(category)
                        }
                    }
                    .pickerStyle(.menu)
                }

                if !listing.category.styles.isEmpty {
                    HStack {
                        Text("Style")
                        Spacer()
                        Picker("Style", selection: $listing.style) {
                            Text("None")
                                .tag("")
                            ForEach(listing.category.styles, id: \.self) { style in
                                Text(style)
                                    .tag(style)
                            }
                        }
                        .pickerStyle(.menu)
                    }
                }

                HStack {
                    Text("Size")
                    Spacer()
                    Picker("Size", selection: $listing.size) {
                        ForEach(ItemSize.allCases, id: \.self) { size in
                            Text(size.rawValue)
                                .tag(size)
                        }
                    }
                    .pickerStyle(.menu)
                }

                HStack {
                    Text("Condition")
                    Spacer()
                    Picker("Condition", selection: $listing.condition) {
                        ForEach(Condition.allCases, id: \.self) { condition in
                            Text(condition.rawValue)
                                .tag(condition)
                        }
                    }
                    .pickerStyle(.menu)
                }

                HStack {
                    Text("Color")
                    Spacer()
                    Picker("Color", selection: $listing.color) {
                        ForEach(ItemColor.allCases, id: \.self) { color in
                            Text(color.rawValue)
                                .tag(color)
                        }
                    }
                    .pickerStyle(.menu)
                }

                Text("Price")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))

                Toggle("Sell it", isOn: $listing.canBuy)

                if listing.canBuy {
                    HStack {
                        Text("Price $")
                        TextField("0", value: $listing.price, format: .number)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }
                }

                Toggle("Rent it", isOn: $listing.canRent)

                if listing.canRent {
                    HStack {
                        Text("Rent $")
                        TextField("0", value: $listing.rentPrice, format: .number)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                    }
                    Stepper("For \(listing.rentDays) days", value: $listing.rentDays, in: 1...30)
                }

                HStack {
                    Text("Original price $")
                    TextField("Optional", value: $listing.originalPrice, format: .number)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                }

                Text("Also show it in")
                    .font(FontName.baskervilleBold.size(17, relativeTo: .headline))

                Toggle("Going Out", isOn: $listing.goingOut)
                Toggle("Game Day", isOn: $listing.gameDay)
            }
            .padding()
            .tint(Color(.maroon))
        }
        .font(FontName.baskerville.size(17))
        .background(Color(.paper).ignoresSafeArea())
        .navigationTitle(listing.id == nil ? "Sell or Rent" : "Edit Listing")
        .navigationBarBackButtonHidden()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) {
                    deletePhotoFiles(newPhotoURLs)
                    dismiss()
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(role: .confirm) {
                    saveData()
                }
                .disabled(!canSave)
            }
        }
        .onChange(of: listing.category) {
            listing.style = ""
        }
        .onChange(of: selectedPhotos) {
            saveImages()
        }
    }

    func saveImages() {
        guard !selectedPhotos.isEmpty else {
            return
        }
        guard let uid = Auth.auth().currentUser?.uid else {
            print("😡 ERROR: No one is signed in, so the photos could not be uploaded.")
            return
        }
        isUploading = true
        let photosToUpload = selectedPhotos
        selectedPhotos = []
        Task {
            for photo in photosToUpload {
                do {
                    guard let data = try await photo.loadTransferable(type: Data.self) else {
                        print("😡 ERROR: Could not read the data of a chosen photo.")
                        continue
                    }
                    let photoReference = Storage.storage().reference().child("listings/\(uid)/\(UUID().uuidString).jpg")
                    let metadata = StorageMetadata()
                    metadata.contentType = "image/jpeg"
                    let _ = try await photoReference.putDataAsync(data, metadata: metadata)
                    let url = try await photoReference.downloadURL()
                    listing.imageURLs.append(url.absoluteString)
                    newPhotoURLs.append(url.absoluteString)
                } catch {
                    print("😡 ERROR: Could not upload a photo for \(listing.title). \(error.localizedDescription)")
                }
            }
            isUploading = false
        }
    }

    func removePhoto(_ imageURL: String) {
        listing.imageURLs = listing.imageURLs.filter { $0 != imageURL }
        removedPhotoURLs.append(imageURL)
    }

    func deletePhotoFiles(_ imageURLs: [String]) {
        Task {
            for imageURL in imageURLs {
                do {
                    try await Storage.storage().reference(forURL: imageURL).delete()
                } catch {
                    print("😡 ERROR: Could not delete an unused photo of \(listing.title) from Storage. \(error.localizedDescription)")
                }
            }
        }
    }

    func saveData() {
        Task {
            do {
                if listing.id == nil {
                    guard let uid = Auth.auth().currentUser?.uid else {
                        print("😡 ERROR: No one is signed in, so \(listing.title) could not be saved.")
                        return
                    }
                    let snapshot = try await Firestore.firestore().collection(CollectionName.users.rawValue).document(uid).getDocument()
                    let appUser = try snapshot.data(as: AppUser.self)
                    listing.ownerUID = uid
                    listing.sellerName = appUser.fullName
                    listing.createdAt = Date()
                }
                let listings = Firestore.firestore().collection(CollectionName.listings.rawValue)
                var document = listings.document()
                if let id = listing.id {
                    document = listings.document(id)
                }
                let data = try Firestore.Encoder().encode(listing)
                try await document.setData(data)
                deletePhotoFiles(removedPhotoURLs)
                dismiss()
            } catch {
                print("😡 ERROR: Could not save \(listing.title). \(error.localizedDescription)")
            }
        }
    }
}

#Preview {
    NavigationStack {
        ListingEditView(listing: Listing())
    }
}
