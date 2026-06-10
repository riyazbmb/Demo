import PhotosUI
import SwiftUI
import UIKit

struct MarketplaceView: View {
    @ObservedObject var viewModel: MarketplaceViewModel
    @State private var pickerItem: PhotosPickerItem?
    @State private var showCamera = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                HStack {
                    Text(viewModel.onlineText)
                    Spacer()
                    Text("Queued: \(viewModel.syncStatus.queuedCount)")
                    Button("Sync") { viewModel.syncNow() }
                }
                createSection
                List(viewModel.listings) { listing in
                    HStack {
                        viewModel.imagePipeline.thumbnail(path: listing.imagePath)
                            .resizable().scaledToFill().frame(width: 48, height: 48).clipShape(RoundedRectangle(cornerRadius: 8))
                        VStack(alignment: .leading) {
                            Text(listing.title).font(.headline)
                            Text("$\(listing.price, specifier: "%.2f")").font(.caption)
                        }
                        Spacer()
                        Button {
                            viewModel.toggleFavorite(id: listing.id)
                        } label: {
                            Image(systemName: listing.isFavorite ? "heart.fill" : "heart")
                                .foregroundStyle(.pink)
                        }
                    }
                }
                .listStyle(.plain)
            }
            .padding()
            .navigationTitle("Offline Market")
            .task { viewModel.onAppear() }
            .onChange(of: pickerItem) { _, newValue in
                guard let newValue else { return }
                Task {
                    if let data = try? await newValue.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        viewModel.selectedImage = image
                    }
                }
            }
            .sheet(isPresented: $showCamera) {
                CameraPicker { image in viewModel.selectedImage = image }
            }
            .alert("Error", isPresented: Binding(get: { viewModel.errorMessage != nil }, set: { _ in viewModel.errorMessage = nil })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var createSection: some View {
        VStack(spacing: 8) {
            TextField("Title", text: $viewModel.titleInput).textFieldStyle(.roundedBorder)
            TextField("Description", text: $viewModel.detailsInput).textFieldStyle(.roundedBorder)
            TextField("Price", text: $viewModel.priceInput).textFieldStyle(.roundedBorder)
            HStack {
                PhotosPicker("Gallery", selection: $pickerItem, matching: .images)
                Button("Camera") { showCamera = true }
                Spacer()
                Button("Add") { viewModel.createListing() }
            }
        }
    }
}
