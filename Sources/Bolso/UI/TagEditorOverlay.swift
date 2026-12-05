import SwiftUI
import BolsoCore

struct TagEditorOverlay: View {
    let item: ClipItemSummary
    let allTags: [String]
    let selection: Set<String>
    let onAdd: (String) -> Void
    let onRemove: (String) -> Void
    let onSave: () -> Void
    let onCancel: () -> Void

    @State private var newTag = ""
    @FocusState private var fieldFocused: Bool

    var body: some View {
        ZStack {
            Color.black.opacity(0.22)
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(alignment: .leading, spacing: 10) {
                Text("Etiquetar")
                    .font(.system(size: 13, weight: .semibold))

                Text(item.preview)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)

                HStack(spacing: 6) {
                    TextField("Nova etiqueta", text: $newTag)
                        .textFieldStyle(.roundedBorder)
                        .focused($fieldFocused)
                        .onSubmit(addNewTag)

                    Button("Adicionar", action: addNewTag)
                        .disabled(trimmedNewTag.isEmpty)
                }

                if allTags.isEmpty {
                    Text("Nenhuma etiqueta ainda. Crie a primeira acima.")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.tertiary)
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 90), spacing: 6)],
                            alignment: .leading,
                            spacing: 6
                        ) {
                            ForEach(allTags, id: \.self) { tag in
                                tagButton(tag)
                            }
                        }
                        .padding(2)
                    }
                    .frame(maxHeight: 180)
                }

                HStack {
                    Spacer()
                    Button("Cancelar", action: onCancel)
                    Button("Salvar", action: onSave)
                        .keyboardShortcut(.defaultAction)
                }
            }
            .padding(16)
            .frame(width: 320)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(nsColor: .windowBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.primary.opacity(0.1))
            )
            .shadow(color: .black.opacity(0.18), radius: 18, y: 6)
        }
        .onAppear { fieldFocused = true }
    }

    private var trimmedNewTag: String {
        newTag.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func addNewTag() {
        guard !trimmedNewTag.isEmpty else { return }
        onAdd(trimmedNewTag)
        newTag = ""
    }

    private func tagButton(_ tag: String) -> some View {
        let isSelected = selection.contains {
            $0.caseInsensitiveCompare(tag) == .orderedSame
        }

        return Button {
            if isSelected {
                onRemove(tag)
            } else {
                onAdd(tag)
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                Text(tag)
                    .lineLimit(1)
            }
            .font(.system(size: 10.5))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(
                        isSelected
                            ? Color.accentColor.opacity(0.14)
                            : Color.secondary.opacity(0.08)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
