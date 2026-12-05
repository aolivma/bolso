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
            HStack(alignment: .top, spacing: 10) {
                leadingIcon

                VStack(alignment: .leading, spacing: 5) {
                    if item.kind == .text {
                        Text(item.preview.isEmpty ? "(vazio)" : item.preview)
                            .font(.system(size: 12.5))
                            .foregroundStyle(isLink ? Color.accentColor : Color.primary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    } else {
                        imagePreview
                    }

                    metadata
                    tags
                }

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
            .background(hovering ? Color.primary.opacity(0.045) : Color.clear)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .contextMenu {
            Button("Copiar") { onCopy() }
            Button(item.isFavorite ? "Remover dos favoritos" : "Favoritar") {
                onToggleFavorite()
            }
            Button("Etiquetar…") { onTag() }
            Divider()
            Button("Excluir", role: .destructive) { onDelete() }
        }
        .help(DateFormatting.tooltip(item.updatedAt))
    }

    private var leadingIcon: some View {
        Image(systemName: item.kind == .image ? "photo" : "doc.text")
            .font(.system(size: 15, weight: .regular))
            .foregroundStyle(.secondary)
            .frame(width: 34, height: 34)
    }

    private var imagePreview: some View {
        Group {
            if let data = item.thumbnail, let image = NSImage(data: data) {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: 220, maxHeight: 96, alignment: .leading)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .strokeBorder(Color.primary.opacity(0.08))
                    )
            } else {
                Text(item.preview)
                    .font(.system(size: 12.5))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var metadata: some View {
        HStack(spacing: 6) {
            Text(DateFormatting.display(item.updatedAt))
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)

            if item.kind == .image {
                Text("\(item.imageWidth)×\(item.imageHeight)")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.tertiary)
            }

            if let sourceApp = item.sourceApp, !sourceApp.isEmpty {
                Text("· \(sourceApp)")
                    .font(.system(size: 10.5))
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            if item.isFavorite {
                Image(systemName: "star.fill")
                    .font(.system(size: 9))
                    .foregroundStyle(.yellow)
            }

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var tags: some View {
        if !item.tags.isEmpty {
            HStack(spacing: 4) {
                ForEach(Array(item.tags.prefix(2)), id: \.self) { tag in
                    Text(tag)
                        .font(.system(size: 9))
                        .lineLimit(1)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Capsule().fill(Color.secondary.opacity(0.12)))
                }

                if item.tags.count > 2 {
                    Text("+\(item.tags.count - 2)")
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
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
