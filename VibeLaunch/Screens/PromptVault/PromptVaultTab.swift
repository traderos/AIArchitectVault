import SwiftUI
import UIKit

struct PromptVaultTab: View {
    @EnvironmentObject private var store: AppStateStore
    @State private var searchText = ""
    @State private var selectedCategory: PromptCategory?
    @State private var favoritesOnly = false
    @State private var selectedPrompt: PromptTemplate?
    @State private var copiedPromptID: UUID?

    private var filteredPrompts: [PromptTemplate] {
        store.prompts.filter { prompt in
            let matchesQuery = searchText.isEmpty ||
                prompt.title.localizedCaseInsensitiveContains(searchText) ||
                prompt.body.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == nil || prompt.category == selectedCategory
            let matchesFavorites = !favoritesOnly || prompt.isFavorite
            return matchesQuery && matchesCategory && matchesFavorites
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                categoryChips
                List {
                    ForEach(filteredPrompts.indices, id: \.self) { idx in
                        promptRow(prompt: filteredPrompts[idx])
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Theme.surfaceBg)
            }
            .background(Theme.surfaceBg.ignoresSafeArea())
            .navigationTitle("Prompt Vault")
            .navigationBarTitleDisplayMode(.large)
            .searchable(text: $searchText, prompt: "Search prompts")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Restore Library") {
                        store.restorePromptLibrary()
                    }
                    .foregroundStyle(Theme.neonBlue)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        favoritesOnly.toggle()
                    } label: {
                        Image(systemName: favoritesOnly ? "star.fill" : "star")
                            .foregroundStyle(favoritesOnly ? Theme.warningOrange : Theme.neonBlue)
                    }
                }
            }
            .sheet(item: $selectedPrompt) { prompt in
                PromptDetailSheet(
                    prompt: prompt,
                    onToggleFavorite: { toggleFavorite(prompt.id) },
                    onCopy: { copyPrompt(prompt.id) }
                )
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
            }
        }
    }

    @ViewBuilder
    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    selectedCategory = nil
                } label: {
                    chipLabel("All", active: selectedCategory == nil)
                }

                ForEach(PromptCategory.allCases) { category in
                    Button {
                        selectedCategory = category
                    } label: {
                        chipLabel(category.rawValue, active: selectedCategory == category)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    @ViewBuilder
    private func promptRow(prompt: PromptTemplate) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(prompt.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Spacer()
                Button {
                    toggleFavorite(prompt.id)
                } label: {
                    Image(systemName: prompt.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(prompt.isFavorite ? Theme.warningOrange : Theme.subtitleGray)
                }
                .buttonStyle(.plain)
            }

            Text(prompt.body)
                .font(.subheadline)
                .foregroundStyle(Theme.subtitleGray)
                .lineLimit(3)

            HStack {
                Text(prompt.category.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Theme.neonBlue)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Theme.neonBlue.opacity(0.12), in: Capsule())

                Spacer()
                Button("Copy") {
                    copyPrompt(prompt.id)
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(copiedPromptID == prompt.id ? Theme.successGreen : Theme.neonBlue)

                Button("Open") {
                    selectedPrompt = prompt
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.neonBlue)
            }
        }
        .padding(.vertical, 8)
        .listRowBackground(Theme.cardBg)
    }

    @ViewBuilder
    private func chipLabel(_ text: String, active: Bool) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(active ? .white : Theme.subtitleGray)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(active ? Theme.neonBlue : Theme.cardBg, in: Capsule())
    }

    private func toggleFavorite(_ id: UUID) {
        guard let idx = store.prompts.firstIndex(where: { $0.id == id }) else { return }
        store.prompts[idx].isFavorite.toggle()
    }

    private func copyPrompt(_ id: UUID) {
        guard let prompt = store.prompts.first(where: { $0.id == id }) else { return }
        UIPasteboard.general.string = prompt.body
        copiedPromptID = id
    }
}

private struct PromptDetailSheet: View {
    let prompt: PromptTemplate
    let onToggleFavorite: () -> Void
    let onCopy: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(prompt.category.rawValue)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Theme.neonBlue)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Theme.neonBlue.opacity(0.12), in: Capsule())

                    Text(prompt.title)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)

                    Text(prompt.body)
                        .font(.body)
                        .foregroundStyle(Theme.subtitleGray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(20)
            }
            .background(Theme.surfaceBg.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(prompt.isFavorite ? "Unfavorite" : "Favorite") {
                        onToggleFavorite()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Copy") {
                        onCopy()
                        dismiss()
                    }
                }
            }
        }
    }
}
