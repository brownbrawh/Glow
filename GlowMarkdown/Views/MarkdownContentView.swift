import SwiftUI
import Markdown
import Highlightr

struct MarkdownContentView: View {
    let markdown: String
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        let document = Document(parsing: markdown)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(document.children.enumerated()), id: \.offset) { _, markup in
                renderBlock(markup)
            }
        }
    }

    @ViewBuilder
    private func renderBlock(_ markup: any Markup) -> some View {
        switch markup {
        case let heading as Heading:
            HeadingView(heading: heading)

        case let paragraph as Paragraph:
            ParagraphView(paragraph: paragraph)
                .padding(.bottom, 12)

        case let codeBlock as CodeBlock:
            CodeBlockCardView(code: codeBlock.code, language: codeBlock.language)
                .padding(.bottom, 16)

        case let list as UnorderedList:
            UnorderedListView(list: list)
                .padding(.bottom, 12)

        case let list as OrderedList:
            OrderedListView(list: list)
                .padding(.bottom, 12)

        case let blockquote as BlockQuote:
            BlockQuoteView(blockquote: blockquote)
                .padding(.bottom, 12)

        case let table as Markdown.Table:
            TableCardView(table: table)
                .padding(.bottom, 16)

        case is ThematicBreak:
            Divider()
                .padding(.vertical, 16)

        case let htmlBlock as HTMLBlock:
            SwiftUI.Text(htmlBlock.rawHTML)
                .font(.system(.body, design: .monospaced))
                .foregroundStyle(.secondary)
                .padding(.bottom, 12)

        default:
            EmptyView()
        }
    }
}

// MARK: - Heading View
struct HeadingView: View {
    let heading: Heading
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack {
            InlineContentView(children: Array(heading.children))
                .font(font)
                .fontWeight(weight)
                .foregroundStyle(color)
            Spacer()
        }
        .padding(.top, topPadding)
        .padding(.bottom, bottomPadding)
    }

    private var font: Font {
        switch heading.level {
        case 1: return .system(size: 32, design: .default)
        case 2: return .system(size: 26, design: .default)
        case 3: return .system(size: 22, design: .default)
        case 4: return .system(size: 18, design: .default)
        case 5: return .system(size: 16, design: .default)
        default: return .system(size: 14, design: .default)
        }
    }

    private var weight: Font.Weight {
        switch heading.level {
        case 1: return .bold
        case 2: return .bold
        case 3: return .semibold
        default: return .semibold
        }
    }

    private var color: Color {
        switch heading.level {
        case 1, 2: return .primary
        case 3: return .primary.opacity(0.95)
        default: return .primary.opacity(0.9)
        }
    }

    private var topPadding: CGFloat {
        switch heading.level {
        case 1: return 24
        case 2: return 20
        case 3: return 16
        default: return 12
        }
    }

    private var bottomPadding: CGFloat {
        switch heading.level {
        case 1: return 16
        case 2: return 12
        default: return 8
        }
    }
}

// MARK: - Paragraph View
struct ParagraphView: View {
    let paragraph: Paragraph
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        InlineContentView(children: Array(paragraph.children))
            .font(.system(size: 15, weight: .regular))
            .lineSpacing(5)
    }
}

// MARK: - Inline Content View
struct InlineContentView: View {
    let children: [any Markup]
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        children.reduce(SwiftUI.Text("")) { result, child in
            result + renderInline(child)
        }
        .textSelection(.enabled)
    }

    private func renderInline(_ markup: any Markup) -> SwiftUI.Text {
        switch markup {
        case let text as Markdown.Text:
            return SwiftUI.Text(text.string)

        case let strong as Strong:
            let inner = Array(strong.children).reduce(SwiftUI.Text("")) { r, c in r + renderInline(c) }
            return inner.bold()

        case let emphasis as Emphasis:
            let inner = Array(emphasis.children).reduce(SwiftUI.Text("")) { r, c in r + renderInline(c) }
            return inner.italic()

        case let code as InlineCode:
            return SwiftUI.Text(code.code)
                .font(.system(.body, design: .monospaced))
                .foregroundColor(colorScheme == .dark ? .pink.opacity(0.9) : .pink)

        case let link as Markdown.Link:
            let inner = Array(link.children).reduce(SwiftUI.Text("")) { r, c in r + renderInline(c) }
            return inner.foregroundColor(.blue).underline()

        case let image as Markdown.Image:
            return SwiftUI.Text("[\(image.title ?? "image")]")
                .foregroundColor(.secondary)

        case is SoftBreak:
            return SwiftUI.Text(" ")

        case is LineBreak:
            return SwiftUI.Text("\n")

        case let strikethrough as Strikethrough:
            let inner = Array(strikethrough.children).reduce(SwiftUI.Text("")) { r, c in r + renderInline(c) }
            return inner.strikethrough()

        default:
            if let container = markup as? any BasicInlineContainer {
                return Array(container.children).reduce(SwiftUI.Text("")) { r, c in r + renderInline(c) }
            }
            return SwiftUI.Text("")
        }
    }
}

// MARK: - Unordered List View
struct UnorderedListView: View {
    let list: UnorderedList
    var indentLevel: Int = 0
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(list.listItems.enumerated()), id: \.offset) { _, item in
                ListItemView(item: item, bullet: "•", indentLevel: indentLevel)
            }
        }
    }
}

// MARK: - Ordered List View
struct OrderedListView: View {
    let list: OrderedList
    var indentLevel: Int = 0
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(list.listItems.enumerated()), id: \.offset) { index, item in
                ListItemView(item: item, bullet: "\(index + 1).", indentLevel: indentLevel)
            }
        }
    }
}

// MARK: - List Item View
struct ListItemView: View {
    let item: ListItem
    let bullet: String
    let indentLevel: Int
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            SwiftUI.Text(bullet)
                .foregroundStyle(.pink)
                .fontWeight(.medium)
                .frame(width: 20, alignment: .trailing)

            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(item.children.enumerated()), id: \.offset) { _, child in
                    renderListContent(child)
                }
            }
        }
        .padding(.leading, CGFloat(indentLevel) * 20)
    }

    @ViewBuilder
    private func renderListContent(_ markup: any Markup) -> some View {
        switch markup {
        case let paragraph as Paragraph:
            InlineContentView(children: Array(paragraph.children))
                .font(.system(size: 15))
                .lineSpacing(4)

        case let nestedList as UnorderedList:
            UnorderedListView(list: nestedList, indentLevel: indentLevel + 1)

        case let nestedList as OrderedList:
            OrderedListView(list: nestedList, indentLevel: indentLevel + 1)

        default:
            EmptyView()
        }
    }
}

// MARK: - Block Quote View
struct BlockQuoteView: View {
    let blockquote: BlockQuote
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(LinearGradient(
                    colors: [.pink.opacity(0.8), .pink.opacity(0.4)],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(width: 4)
                .clipShape(RoundedRectangle(cornerRadius: 2))

            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(blockquote.children.enumerated()), id: \.offset) { _, child in
                    if let paragraph = child as? Paragraph {
                        InlineContentView(children: Array(paragraph.children))
                            .font(.system(size: 15))
                            .italic()
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(.leading, 16)
            .padding(.vertical, 8)
        }
        .padding(.leading, 4)
    }
}

// MARK: - Table Card View
struct TableCardView: View {
    let table: Markdown.Table
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            TableHeaderRow(table: table)
            Divider()
            TableBodyRows(table: table)
        }
        .background(tableBackground)
        .overlay(tableBorder)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private var tableBackground: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(colorScheme == .dark
                ? Color.white.opacity(0.05)
                : Color.black.opacity(0.03))
    }

    private var tableBorder: some View {
        RoundedRectangle(cornerRadius: 10)
            .stroke(colorScheme == .dark
                ? Color.white.opacity(0.1)
                : Color.black.opacity(0.1), lineWidth: 1)
    }
}

// MARK: - Table Header Row
struct TableHeaderRow: View {
    let table: Markdown.Table
    @Environment(\.colorScheme) var colorScheme

    private var headerCells: [Markdown.Table.Cell] {
        Array(table.head.cells)
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(headerCells.enumerated()), id: \.offset) { index, cell in
                TableCellContentView(cell: cell)
                    .font(.system(size: 13, weight: .semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(colorScheme == .dark
                        ? Color.pink.opacity(0.15)
                        : Color.pink.opacity(0.1))

                if index < headerCells.count - 1 {
                    Divider()
                }
            }
        }
    }
}

// MARK: - Table Body Rows
struct TableBodyRows: View {
    let table: Markdown.Table
    @Environment(\.colorScheme) var colorScheme

    private var bodyRows: [[Markdown.Table.Cell]] {
        table.body.rows.map { Array($0.cells) }
    }

    var body: some View {
        ForEach(Array(bodyRows.enumerated()), id: \.offset) { rowIndex, row in
            TableBodyRowView(row: row, rowIndex: rowIndex, totalRows: bodyRows.count)
        }
    }
}

// MARK: - Table Body Row View
struct TableBodyRowView: View {
    let row: [Markdown.Table.Cell]
    let rowIndex: Int
    let totalRows: Int
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(Array(row.enumerated()), id: \.offset) { cellIndex, cell in
                    TableCellContentView(cell: cell)
                        .font(.system(size: 13))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    if cellIndex < row.count - 1 {
                        Divider()
                    }
                }
            }
            .background(rowBackground)

            if rowIndex < totalRows - 1 {
                Divider()
            }
        }
    }

    private var rowBackground: Color {
        if rowIndex % 2 == 0 {
            return Color.clear
        } else {
            return colorScheme == .dark ? Color.white.opacity(0.03) : Color.black.opacity(0.02)
        }
    }
}

// MARK: - Table Cell Content View
struct TableCellContentView: View {
    let cell: Markdown.Table.Cell
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        InlineContentView(children: Array(cell.children))
            .textSelection(.enabled)
    }
}

// MARK: - Code Block Card View
struct CodeBlockCardView: View {
    let code: String
    let language: String?
    @Environment(\.colorScheme) var colorScheme

    @State private var highlightedCode: NSAttributedString?

    private var highlightr: Highlightr? {
        let h = Highlightr()
        h?.setTheme(to: colorScheme == .dark ? "atom-one-dark" : "atom-one-light")
        return h
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header with language and copy button
            HStack {
                if let lang = language, !lang.isEmpty {
                    SwiftUI.Text(lang.uppercased())
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.pink.opacity(0.8))
                }
                Spacer()
                Button {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(code, forType: .string)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.on.doc")
                        SwiftUI.Text("Copy")
                    }
                    .font(.system(size: 11))
                }
                .buttonStyle(.borderless)
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 8)

            Divider()
                .opacity(0.5)

            // Code content
            ScrollView(.horizontal, showsIndicators: false) {
                if let highlighted = highlightedCode {
                    SwiftUI.Text(AttributedString(highlighted))
                        .font(.system(size: 13, design: .monospaced))
                        .textSelection(.enabled)
                        .padding(14)
                } else {
                    SwiftUI.Text(code)
                        .font(.system(size: 13, design: .monospaced))
                        .textSelection(.enabled)
                        .padding(14)
                }
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(colorScheme == .dark
                    ? Color(white: 0.08)
                    : Color(white: 0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(colorScheme == .dark
                    ? Color.white.opacity(0.1)
                    : Color.black.opacity(0.08), lineWidth: 1)
        )
        .onAppear { highlightCode() }
        .onChange(of: colorScheme) { _, _ in highlightCode() }
    }

    private func highlightCode() {
        guard let highlightr = highlightr else { return }
        if let lang = language, !lang.isEmpty {
            highlightedCode = highlightr.highlight(code, as: lang)
        } else {
            highlightedCode = highlightr.highlight(code)
        }
    }
}
