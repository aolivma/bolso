import SwiftUI
import AppKit
import BolsoCore

struct ClipRowView: View {
    let item: ClipItemSummary
    let onCopy: () -> Void
    let onToggleFavorite: () -> Void
    let onTag: () -> Void
    let onDelete: () -> Void

    @State private var hovering = false

    var body: some View {
        Button(action: onCopy) {
            HStack(alignment: .top, spacing: Theme.Layout.rowSpacing) {
                leadingIcon

                VStack(alignment: .leading, spacing: Theme.Layout.rowContentSpacing) {
                    if item.kind == .text {
                        Text(item.preview.isEmpty ? UIStrings.Row.emptyPreview : item.preview)
                            .font(Theme.Typography.rowPreview)
                            .foregroundStyle(isLink ? Theme.Colors.accent : Theme.Colors.primaryText)
                            .lineLimit(Theme.Limits.previewLines)
                            .multilineTextAlignment(.leading)
                    } else {
                        imagePreview
                    }

                    metadata
                    tags
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, Theme.Layout.rowHorizontalPadding)
            .padding(.vertical, Theme.Layout.rowVerticalPadding)
            .contentShape(Rectangle())
            .background(hovering ? Theme.Colors.rowHoverBackground : Theme.Colors.clear)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .contextMenu {
            Button(UIStrings.Row.copy) { onCopy() }
            Button(item.isFavorite ? UIStrings.Row.unfavorite : UIStrings.Row.favorite) {
                onToggleFavorite()
            }
            Button(UIStrings.Row.tag) { onTag() }
            Divider()
            Button(UIStrings.Row.delete, role: .destructive) { onDelete() }
        }
        .help(DateFormatting.tooltip(item.updatedAt))
    }

    private var leadingIcon: some View {
        Image(systemName: item.kind == .image ? Theme.Icons.image : Theme.Icons.text)
            .font(Theme.Typography.rowLeadingIcon)
            .foregroundStyle(Theme.Colors.secondaryText)
            .frame(width: Theme.Layout.rowIconSize, height: Theme.Layout.rowIconSize)
    }

    private var imagePreview: some View {
        Group {
            if let data = item.thumbnail, let image = NSImage(data: data) {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(
                        maxWidth: Theme.Layout.previewMaxWidth,
                        maxHeight: Theme.Layout.previewMaxHeight,
                        alignment: .leading
                    )
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Layout.previewCornerRadius))
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.Layout.previewCornerRadius)
                            .strokeBorder(Theme.Colors.imageBorder)
                    )
            } else {
                Text(item.preview)
                    .font(Theme.Typography.rowPreview)
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
        }
    }

    private var metadata: some View {
        HStack(spacing: Theme.Layout.metadataSpacing) {
            Text(DateFormatting.display(item.updatedAt))
                .font(Theme.Typography.rowMetadata)
                .foregroundStyle(Theme.Colors.secondaryText)

            if item.kind == .image {
                Text(UIStrings.Row.imageDimensions(width: item.imageWidth, height: item.imageHeight))
                    .font(Theme.Typography.rowMetadata)
                    .foregroundStyle(Theme.Colors.tertiaryText)
            }

            if let sourceApp = item.sourceApp, !sourceApp.isEmpty {
                Text(UIStrings.Row.source(sourceApp))
                    .font(Theme.Typography.rowMetadata)
                    .foregroundStyle(Theme.Colors.tertiaryText)
                    .lineLimit(Theme.Limits.singleLine)
            }

            if item.isFavorite {
                Image(systemName: Theme.Icons.favoriteFilled)
                    .font(Theme.Typography.favoriteBadge)
                    .foregroundStyle(Theme.Colors.favorite)
            }

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var tags: some View {
        if !item.tags.isEmpty {
            HStack(spacing: Theme.Layout.tagSpacing) {
                ForEach(Array(item.tags.prefix(Theme.Limits.visibleTags)), id: \.self) { tag in
                    Text(tag)
                        .font(Theme.Typography.tag)
                        .lineLimit(Theme.Limits.singleLine)
                        .padding(.horizontal, Theme.Layout.tagHorizontalPadding)
                        .padding(.vertical, Theme.Layout.tagVerticalPadding)
                        .background(Capsule().fill(Theme.Colors.tagBackground))
                }

                if item.tags.count > Theme.Limits.visibleTags {
                    Text(UIStrings.Row.moreTags(item.tags.count - Theme.Limits.visibleTags))
                        .font(Theme.Typography.tag)
                        .foregroundStyle(Theme.Colors.secondaryText)
                }
            }
        }
    }

    private var isLink: Bool {
        guard item.kind == .text else { return false }
        let trimmed = item.preview.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://")
    }
}
