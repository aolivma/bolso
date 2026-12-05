import SwiftUI

struct AboutView: View {
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider()
                .padding(.horizontal, Theme.Layout.aboutHorizontalPadding)
                .padding(.vertical, Theme.Layout.aboutDividerPadding)
            details
            Spacer(minLength: Theme.Layout.aboutSpacerMinLength)
            footer
        }
        .frame(
            width: Theme.Layout.aboutWindowWidth,
            height: Theme.Layout.aboutWindowHeight
        )
        .background(Theme.Colors.windowBackground)
        .onExitCommand(perform: onClose)
    }

    private var header: some View {
        VStack(spacing: Theme.Layout.aboutHeaderSpacing) {
            Image(nsImage: PocketIcon.appIconImage(size: Theme.Layout.aboutIconSize))
                .resizable()
                .interpolation(.high)
                .frame(width: Theme.Layout.aboutIconSize, height: Theme.Layout.aboutIconSize)
                .accessibilityHidden(true)

            Text(UIStrings.App.name)
                .font(Theme.Typography.aboutTitle)
                .foregroundStyle(Theme.Colors.primaryText)

            Text(AppInfo.versionDisplay)
                .font(Theme.Typography.aboutVersion)
                .foregroundStyle(Theme.Colors.secondaryText)

            Text(UIStrings.About.tagline)
                .font(Theme.Typography.aboutBody)
                .foregroundStyle(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, Theme.Layout.aboutTopPadding)
        .padding(.horizontal, Theme.Layout.aboutHorizontalPadding)
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.aboutBodySpacing) {
            Text(UIStrings.About.summary)
                .font(Theme.Typography.aboutBody)
                .foregroundStyle(Theme.Colors.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(UIStrings.About.highlights, id: \.self) { highlight in
                HStack(alignment: .top, spacing: 7) {
                    Image(systemName: Theme.Icons.aboutHighlight)
                        .font(Theme.Typography.aboutHighlightIcon)
                        .foregroundStyle(Theme.Colors.accent)
                        .padding(.top, 1)

                    Text(highlight)
                        .font(Theme.Typography.aboutHighlight)
                        .foregroundStyle(Theme.Colors.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Theme.Layout.aboutHorizontalPadding)
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text(UIStrings.About.privacy)
                .font(Theme.Typography.aboutFootnote)
                .foregroundStyle(Theme.Colors.secondaryText)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text(UIStrings.About.developer)
                .font(Theme.Typography.aboutFootnote)
                .foregroundStyle(Theme.Colors.secondaryText)

            Text(UIStrings.About.copyright)
                .font(Theme.Typography.aboutFootnote)
                .foregroundStyle(Theme.Colors.tertiaryText)

            Button(UIStrings.About.close) {
                onClose()
            }
            .keyboardShortcut(.defaultAction)
            .padding(.top, Theme.Layout.aboutCloseTopPadding)
        }
        .padding(.horizontal, Theme.Layout.aboutHorizontalPadding)
        .padding(.bottom, Theme.Layout.aboutBottomPadding)
    }
}
