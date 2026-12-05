import Foundation
import SwiftUI

/// Centraliza dimensões, cores, tipografia e demais valores visuais da interface.
enum Theme {
    enum Layout {
        static let popoverWidth: CGFloat = 400
        static let popoverHeight: CGFloat = 600

        static let contentHorizontalPadding: CGFloat = 14

        static let headerSpacing: CGFloat = 10
        static let headerTopPadding: CGFloat = 12
        static let headerBottomPadding: CGFloat = 8
        static let headerTitleTracking: CGFloat = 0.7

        static let searchSpacing: CGFloat = 6
        static let searchHeight: CGFloat = 30
        static let searchHorizontalPadding: CGFloat = 10
        static let searchCornerRadius: CGFloat = 8

        static let filterSpacing: CGFloat = 6
        static let filterBarVerticalPadding: CGFloat = 8
        static let filterButtonVerticalPadding: CGFloat = 5
        static let filterCornerRadius: CGFloat = 6

        static let listBottomPadding: CGFloat = 8
        static let rowDividerLeadingInset: CGFloat = 58

        static let rowSpacing: CGFloat = 10
        static let rowContentSpacing: CGFloat = 5
        static let rowHorizontalPadding: CGFloat = 14
        static let rowVerticalPadding: CGFloat = 9
        static let rowIconSize: CGFloat = 34

        static let previewMaxWidth: CGFloat = 220
        static let previewMaxHeight: CGFloat = 96
        static let previewCornerRadius: CGFloat = 6

        static let metadataSpacing: CGFloat = 6

        static let tagSpacing: CGFloat = 4
        static let tagHorizontalPadding: CGFloat = 5
        static let tagVerticalPadding: CGFloat = 1

        static let footerSpacing: CGFloat = 8
        static let footerVerticalPadding: CGFloat = 7

        static let emptyStateSpacing: CGFloat = 8
        static let emptyStatePadding: CGFloat = 24

        static let editorWidth: CGFloat = 320
        static let editorPadding: CGFloat = 16
        static let editorSpacing: CGFloat = 10
        static let editorFieldSpacing: CGFloat = 6
        static let editorCornerRadius: CGFloat = 12
        static let editorTagGridMinimumWidth: CGFloat = 90
        static let editorTagGridSpacing: CGFloat = 6
        static let editorTagGridPadding: CGFloat = 2
        static let editorTagsMaxHeight: CGFloat = 180
        static let editorTagHorizontalPadding: CGFloat = 8
        static let editorTagVerticalPadding: CGFloat = 4
        static let editorTagCornerRadius: CGFloat = 6
        static let editorShadowRadius: CGFloat = 18
        static let editorShadowY: CGFloat = 6

        static let aboutWindowWidth: CGFloat = 360
        static let aboutWindowHeight: CGFloat = 480
        static let aboutIconSize: CGFloat = 88
        static let aboutTopPadding: CGFloat = 24
        static let aboutHorizontalPadding: CGFloat = 28
        static let aboutHeaderSpacing: CGFloat = 6
        static let aboutDividerPadding: CGFloat = 16
        static let aboutBodySpacing: CGFloat = 9
        static let aboutSpacerMinLength: CGFloat = 18
        static let aboutCloseTopPadding: CGFloat = 18
        static let aboutBottomPadding: CGFloat = 20
    }

    enum Limits {
        static let singleLine = 1
        static let previewLines = 2
        static let editorPreviewLines = 2
        static let visibleTags = 2
    }

    enum Typography {
        static let headerBrand = Font.system(size: 11, weight: .bold)
        static let headerTitle = Font.system(size: 11, weight: .semibold)
        static let headerIcon = Font.system(size: 13)
        static let searchIcon = Font.system(size: 12)
        static let searchField = Font.system(size: 13)
        static let filterLabel = Font.system(size: 11, weight: .medium)
        static let rowPreview = Font.system(size: 12.5)
        static let rowLeadingIcon = Font.system(size: 15, weight: .regular)
        static let rowMetadata = Font.system(size: 10.5)
        static let favoriteBadge = Font.system(size: 9)
        static let tag = Font.system(size: 9)
        static let footer = Font.system(size: 10)
        static let emptyIcon = Font.system(size: 28)
        static let emptyTitle = Font.system(size: 12, weight: .medium)
        static let emptySubtitle = Font.system(size: 10.5)
        static let editorTitle = Font.system(size: 13, weight: .semibold)
        static let editorPreview = Font.system(size: 10.5)
        static let editorTag = Font.system(size: 10.5)
        static let aboutTitle = Font.system(size: 24, weight: .bold)
        static let aboutVersion = Font.system(size: 11)
        static let aboutBody = Font.system(size: 12)
        static let aboutHighlight = Font.system(size: 11.5)
        static let aboutHighlightIcon = Font.system(size: 11)
        static let aboutFootnote = Font.system(size: 10)
    }

    enum Colors {
        static let windowBackground = Color(nsColor: .windowBackgroundColor)
        static let controlBackground = Color(nsColor: .controlBackgroundColor)

        static let primaryText = Color.primary
        static let secondaryText = Color.secondary
        static let tertiaryText = Color(nsColor: .tertiaryLabelColor)
        static let accent = Color.accentColor
        static let favorite = Color.yellow
        static let paused = Color.orange
        static let clear = Color.clear

        static let rowHoverBackground = Color.primary.opacity(0.045)
        static let searchBorder = Color.primary.opacity(0.08)
        static let imageBorder = Color.primary.opacity(0.08)
        static let filterSelectedBackground = Color.accentColor.opacity(0.16)
        static let tagBackground = Color.secondary.opacity(0.12)

        static let editorOverlay = Color.black.opacity(0.22)
        static let editorBorder = Color.primary.opacity(0.1)
        static let editorShadow = Color.black.opacity(0.18)
        static let editorTagSelectedBackground = Color.accentColor.opacity(0.14)
        static let editorTagBackground = Color.secondary.opacity(0.08)
    }

    enum Icons {
        static let statusBar = "doc.on.clipboard"
        static let favoriteOutline = "star"
        static let favoriteFilled = "star.fill"
        static let settings = "gearshape"
        static let info = "info.circle"
        static let search = "magnifyingglass"
        static let clearSearch = "xmark.circle.fill"
        static let pause = "pause.circle"
        static let resume = "play.circle"
        static let pausedIndicator = "pause.fill"
        static let check = "checkmark"
        static let checkCircleFilled = "checkmark.circle.fill"
        static let circle = "circle"
        static let text = "doc.text"
        static let image = "photo"
        static let emptyDefault = "doc.on.clipboard"
        static let aboutHighlight = "checkmark.circle.fill"
    }

    enum Timing {
        static let searchDebounce: TimeInterval = 0.15
        static let popoverReopenGuard: TimeInterval = 0.2
        static let launchShowDelay: TimeInterval = 0.8
    }
}
