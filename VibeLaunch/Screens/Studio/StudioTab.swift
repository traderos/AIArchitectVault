import SwiftUI
import PhotosUI
import Photos
import UniformTypeIdentifiers
import UIKit

struct StudioTab: View {
    @EnvironmentObject private var store: AppStateStore
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var sourceImages: [UIImage] = []
    @State private var renderedImagesByTask: [ScreenshotTask.ID: [UIImage]] = [:]
    @State private var isShowingShareSheet = false
    @State private var errorMessage: String?
    @State private var infoMessage: String?
    @State private var isProcessing = false
    @State private var outputURLs: [URL] = []

    private var completedCount: Int {
        store.screenshotTasks.filter(\.isCompleted).count
    }

    private var totalConvertedCount: Int {
        renderedImagesByTask.values.reduce(0) { $0 + $1.count }
    }

    private var firstPreviewImage: UIImage? {
        renderedImagesByTask.values.first?.first
    }

    var body: some View {
        NavigationStack {
            List {
                imageInputSection
                autoConvertSection
                outputSection
                progressSection
                requiredExportsSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.surfaceBg.ignoresSafeArea())
            .navigationTitle("The Studio")
            .navigationBarTitleDisplayMode(.large)
            .onChange(of: selectedItems) { _, newItems in
                guard !newItems.isEmpty else { return }
                loadImages(from: newItems)
            }
            .alert("Image Processing Error", isPresented: Binding(get: {
                errorMessage != nil
            }, set: { shouldShow in
                if !shouldShow { errorMessage = nil }
            })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
            .alert("Studio Update", isPresented: Binding(get: {
                infoMessage != nil
            }, set: { shouldShow in
                if !shouldShow { infoMessage = nil }
            })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(infoMessage ?? "")
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset") {
                        store.screenshotTasks = ScreenshotTask.defaults
                        sourceImages = []
                        renderedImagesByTask = [:]
                        outputURLs = []
                    }
                    .foregroundStyle(Theme.neonBlue)
                }
            }
            .sheet(isPresented: $isShowingShareSheet) {
                ActivityViewController(items: outputURLs)
            }
        }
    }

    private var imageInputSection: some View {
        Section("Image Input") {
            PhotosPicker(selection: $selectedItems, maxSelectionCount: 20, matching: .images) {
                Label(sourceImages.isEmpty ? "Choose from Photos" : "Replace Selection", systemImage: "photo.on.rectangle.angled")
                    .foregroundStyle(Theme.neonBlue)
            }

            if sourceImages.isEmpty {
                Text("No screenshots selected.")
                    .font(.caption)
                    .foregroundStyle(Theme.subtitleGray)
            } else {
                Text("\(sourceImages.count) screenshot(s) selected")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.neonBlue)
                previewImage(sourceImages[0])
            }
        }
        .listRowBackground(Theme.cardBg)
    }

    private var autoConvertSection: some View {
        Section("Auto Convert") {
            Text("One tap converts your uploaded screenshots into all 4 required App Store sizes.")
                .font(.caption)
                .foregroundStyle(Theme.subtitleGray)
            Button {
                processAllRequiredSizes()
            } label: {
                if isProcessing {
                    ProgressView()
                } else {
                    Label("Generate All Required Sizes", systemImage: "wand.and.stars")
                }
            }
            .disabled(sourceImages.isEmpty || isProcessing)
            .foregroundStyle(Theme.neonBlue)
        }
        .listRowBackground(Theme.cardBg)
    }

    private var outputSection: some View {
        Section("Output") {
            if totalConvertedCount > 0 {
                Text("\(totalConvertedCount) converted screenshot(s)")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.successGreen)
                if let firstPreviewImage {
                    previewImage(firstPreviewImage)
                }
                Button {
                    requestPhotosPermission()
                } label: {
                    Label("Grant Photos Access", systemImage: "lock.open")
                        .foregroundStyle(Theme.neonBlue)
                }
                Button {
                    isShowingShareSheet = true
                } label: {
                    Label("Export / Share All", systemImage: "square.and.arrow.up")
                        .foregroundStyle(Theme.neonBlue)
                }
                Button {
                    saveAllToPhotos()
                } label: {
                    Label("Save All to Photos", systemImage: "square.and.arrow.down")
                        .foregroundStyle(Theme.neonBlue)
                }
            } else {
                Text("No export generated yet")
                    .foregroundStyle(Theme.subtitleGray)
            }
        }
        .listRowBackground(Theme.cardBg)
    }

    private var progressSection: some View {
        Section("Progress") {
            VStack(alignment: .leading, spacing: 8) {
                Text("Screenshot Production")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("\(completedCount)/\(store.screenshotTasks.count) completed")
                    .font(.subheadline)
                    .foregroundStyle(Theme.subtitleGray)
            }
            .padding(.vertical, 6)
        }
        .listRowBackground(Theme.cardBg)
    }

    private var requiredExportsSection: some View {
        Section("Required Exports") {
            ForEach(store.screenshotTasks.indices, id: \.self) { idx in
                taskRow(idx: idx)
            }
        }
        .headerProminence(.increased)
    }

    private func previewImage(_ image: UIImage) -> some View {
        Image(uiImage: image)
            .resizable()
            .scaledToFit()
            .frame(maxHeight: 220)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Theme.cardBorder, lineWidth: 1)
            )
    }

    @ViewBuilder
    private func taskRow(idx: Int) -> some View {
        let task = store.screenshotTasks[idx]
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .foregroundStyle(.white)
                Text(task.size)
                    .font(.caption)
                    .foregroundStyle(Theme.subtitleGray)
            }
            Spacer()
            Button {
                store.screenshotTasks[idx].isCompleted.toggle()
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? Theme.successGreen : Theme.subtitleGray)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
        .listRowBackground(Theme.cardBg)
    }

    private func loadImages(from items: [PhotosPickerItem]) {
        Task { @MainActor in
            var loaded: [UIImage] = []
            for item in items {
                if let image = await loadUIImage(from: item) {
                    loaded.append(image)
                }
            }
            guard !loaded.isEmpty else {
                errorMessage = "Couldn't load the selected photos. Try picking JPEG/PNG, or pick one image at a time."
                return
            }
            sourceImages = loaded
            renderedImagesByTask = [:]
            outputURLs = []
            selectedItems = []
        }
    }

    /// Loads UIImage from picker: `Data` works for most formats; `NSItemProvider` covers HEIC and edge cases.
    private func loadUIImage(from item: PhotosPickerItem) async -> UIImage? {
        if let data = try? await item.loadTransferable(type: Data.self),
           let image = UIImage(data: data) {
            return image
        }
        return await withCheckedContinuation { continuation in
            let provider = item.itemProvider
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { object, _ in
                    continuation.resume(returning: object as? UIImage)
                }
                return
            }
            if provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) {
                provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { data, _ in
                    guard let data else {
                        continuation.resume(returning: nil)
                        return
                    }
                    continuation.resume(returning: UIImage(data: data))
                }
                return
            }
            continuation.resume(returning: nil)
        }
    }

    private func processAllRequiredSizes() {
        guard !sourceImages.isEmpty else { return }
        isProcessing = true
        defer { isProcessing = false }

        var grouped: [ScreenshotTask.ID: [UIImage]] = [:]
        var urls: [URL] = []

        for task in store.screenshotTasks {
            let tokens = task.size
                .components(separatedBy: "x")
                .map { $0.trimmingCharacters(in: .whitespaces) }
            let parsedWidth = Double(tokens.first ?? "")
            let parsedHeight = Double(tokens.dropFirst().first ?? "")
            guard tokens.count == 2,
                  let parsedWidth,
                  let parsedHeight else {
                errorMessage = "Couldn't parse target size '\(task.size)'."
                return
            }
            let width = CGFloat(parsedWidth)
            let height = CGFloat(parsedHeight)

            var convertedForTask: [UIImage] = []
            for image in sourceImages {
                guard let resized = ScreenshotProcessor.resizeAndFlatten(
                    image: image,
                    targetSize: CGSize(width: width, height: height)
                ) else {
                    errorMessage = "Image generation failed."
                    return
                }
                convertedForTask.append(resized)
            }

            grouped[task.id] = convertedForTask
            urls.append(contentsOf: makeExportURLs(images: convertedForTask, taskTitle: task.title))

            if let idx = store.screenshotTasks.firstIndex(where: { $0.id == task.id }) {
                store.screenshotTasks[idx].isCompleted = true
            }
        }

        renderedImagesByTask = grouped
        outputURLs = urls
    }

    private func makeExportURLs(images: [UIImage], taskTitle: String) -> [URL] {
        let runId = UUID().uuidString.prefix(8)
        return images.enumerated().compactMap { index, image in
            guard let data = image.jpegData(compressionQuality: 0.95) else { return nil }
            let safeName = taskTitle.replacingOccurrences(of: " ", with: "-").lowercased()
            let filename = "\(safeName)-\(runId)-\(index + 1).jpg"
            let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent(filename)
            try? data.write(to: tempURL, options: .atomic)
            return tempURL
        }
    }

    private func saveAllToPhotos() {
        let allImages = renderedImagesByTask.values.flatMap { $0 }
        guard !allImages.isEmpty else { return }
        saveToPhotos(images: allImages)
    }

    /// Saving new assets only — use `.addOnly` so iOS shows “Add Photos Only” (matches Info.plist add key).
    private func saveToPhotos(images: [UIImage]) {
        let currentStatus = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        switch currentStatus {
        case .authorized, .limited:
            commitPhotoSave(images)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        commitPhotoSave(images)
                    } else {
                        errorMessage = "Photos access was denied. In Settings → VibeLaunch → Photos, choose “Add Photos Only” or “All Photos.”"
                    }
                }
            }
        case .denied, .restricted:
            errorMessage = "Photos access is off. Open Settings → VibeLaunch → Photos and allow adding photos."
        @unknown default:
            errorMessage = "Unknown Photos permission state."
        }
    }

    private func requestPhotosPermission() {
        let currentStatus = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        switch currentStatus {
        case .authorized, .limited:
            infoMessage = "Photos access is ready. You can save exports to your library."
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        infoMessage = "You can now save converted screenshots to Photos."
                    } else {
                        errorMessage = "Photos access denied. Enable it in Settings → VibeLaunch → Photos."
                    }
                }
            }
        case .denied, .restricted:
            errorMessage = "Photos access is off. Open Settings → VibeLaunch → Photos."
        @unknown default:
            errorMessage = "Unknown Photos permission state."
        }
    }

    private func commitPhotoSave(_ images: [UIImage]) {
        PHPhotoLibrary.shared().performChanges {
            for image in images {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
        } completionHandler: { success, error in
            DispatchQueue.main.async {
                if success {
                    infoMessage = "Saved \(images.count) screenshot(s) to Photos."
                } else if let error {
                    errorMessage = "Save failed: \(error.localizedDescription)"
                } else {
                    errorMessage = "Save failed for an unknown reason."
                }
            }
        }
    }
}

private struct ActivityViewController: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

private enum ScreenshotProcessor {
    static func resizeAndFlatten(image: UIImage, targetSize: CGSize) -> UIImage? {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true

        let renderer = UIGraphicsImageRenderer(size: targetSize, format: format)
        return renderer.image { context in
            UIColor.black.setFill()
            context.fill(CGRect(origin: .zero, size: targetSize))

            let fittedRect = aspectFillRect(for: image.size, in: targetSize)
            image.draw(in: fittedRect)
        }
    }

    private static func aspectFillRect(for imageSize: CGSize, in targetSize: CGSize) -> CGRect {
        let widthScale = targetSize.width / imageSize.width
        let heightScale = targetSize.height / imageSize.height
        let scale = max(widthScale, heightScale)

        let scaledSize = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let origin = CGPoint(
            x: (targetSize.width - scaledSize.width) / 2,
            y: (targetSize.height - scaledSize.height) / 2
        )

        return CGRect(origin: origin, size: scaledSize)
    }
}
