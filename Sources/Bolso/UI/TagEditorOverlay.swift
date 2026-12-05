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
            Theme.Colors.editorOverlay
                .ignoresSafeArea()
                .onTapGesture(perform: onCancel)

            VStack(alignment: .leading, spacing: Theme.Layout.editorSpacing) {
                Text(UIStrings.TagEditor.title)
                    .font(Theme.Typography.editorTitle)

                Text(item.preview)
                    .font(Theme.Typography.editorPreview)
                    .foregroundStyle(Theme.Colors.secondaryText)
                    .lineLimit(Theme.Limits.editorPreviewLines)

                HStack(spacing: Theme.Layout.editorFieldSpacing) {
                    TextField(UIStrings.TagEditor.newTagPlaceholder, text: $newTag)
                        .textFieldStyle(.roundedBorder)
                        .focused($fieldFocused)
                        .onSubmit(addNewTag)

                    Button(UIStrings.TagEditor.add, action: addNewTag)
                        .disabled(trimmedNewTag.isEmpty)
                }

                if allTags.isEmpty {
                    Text(UIStrings.TagEditor.empty)
                        .font(Theme.Typography.editorPreview)
                        .foregroundStyle(Theme.Colors.tertiaryText)
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: [
                                GridItem(
                                    .adaptive(minimum: Theme.Layout.editorTagGridMinimumWidth),
                                    spacing: Theme.Layout.editorTagGridSpacing
                                )
                            ],
                            alignment: .leading,
                            spacing: Theme.Layout.editorTagGridSpacing
                        ) {
                            ForEach(allTags, id: \.self) { tag in
                                tagButton(tag)
                            }
                        }
                        .padding(Theme.Layout.editorTagGridPadding)
                    }
                    .frame(maxHeight: Theme.Layout.editorTagsMaxHeight)
                }

                HStack {
                    Spacer()
                    Button(UIStrings.TagEditor.cancel, action: onCancel)
                    Button(UIStrings.TagEditor.save, action: onSave)
                        .keyboardShortcut(.defaultAction)
                }
            }
            .padding(Theme.Layout.editorPadding)
            .frame(width: Theme.Layout.editorWidth)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.editorCornerRadius)
                    .fill(Theme.Colors.windowBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.Layout.editorCornerRadius)
                    .strokeBorder(Theme.Colors.editorBorder)
            )
            .shadow(
                color: Theme.Colors.editorShadow,
                radius: Theme.Layout.editorShadowRadius,
                y: Theme.Layout.editorShadowY
            )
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
            HStack(spacing: Theme.Layout.tagSpacing) {
                Image(systemName: isSelected ? Theme.Icons.checkCircleFilled : Theme.Icons.circle)
                Text(tag)
                    .lineLimit(Theme.Limits.singleLine)
            }
            .font(Theme.Typography.editorTag)
            .padding(.horizontal, Theme.Layout.editorTagHorizontalPadding)
            .padding(.vertical, Theme.Layout.editorTagVerticalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: Theme.Layout.editorTagCornerRadius)
                    .fill(
                        isSelected
                            ? Theme.Colors.editorTagSelectedBackground
                            : Theme.Colors.editorTagBackground
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
