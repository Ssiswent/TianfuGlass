import SwiftUI
import UIKit
import UniformTypeIdentifiers

@main
struct TianfuGlassApp: App {
    var body: some Scene {
        WindowGroup {
            TianfuGlassHomeView()
        }
    }
}

private struct TianfuGlassHomeView: View {
    private let cookieExample = "TGT=xxx; CNZZDATA1280142547=xxx; BA31C2997F81913F=xxx; UM_distinctid=xxx;"
    @State private var exampleCopied = false
    @State private var setupExpanded = false
    @State private var exampleExpanded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    CookieFormatterCard()

                    DisclosureGroup(isExpanded: $setupExpanded) {
                        VStack(alignment: .leading, spacing: 13) {
                            Text("1. 在已有的天府通快捷指令中，将 Cookie 文本替换为有效值；其他接口步骤无需修改。")
                            Text("2. 在「如果 字典值 有任何值」的成功分支中，添加「显示天府通乘车码」。")
                            Text("3. 将「乘车码内容」选为「字典值」，开启「运行时显示」。")
                            Text("4. 在「否则」分支中添加「提示更新 Cookie」。")
                        }
                        .font(.subheadline)
                        .padding(.top, 12)
                    } label: {
                        Label("快捷指令设置", systemImage: "bolt.fill")
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))

                    DisclosureGroup(isExpanded: $exampleExpanded) {
                        VStack(alignment: .leading, spacing: 13) {
                            Button {
                                UIPasteboard.general.string = cookieExample
                                exampleCopied = true
                            } label: {
                                Label(
                                    exampleCopied ? "已复制" : "复制格式",
                                    systemImage: exampleCopied ? "checkmark" : "doc.on.doc"
                                )
                            }
                            .buttonStyle(.glass)
                            .font(.caption)

                            Text("将每个 xxx 替换为自己的有效 Cookie 值：")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)

                            Text("""
                            TGT=xxx;
                            CNZZDATA1280142547=xxx;
                            BA31C2997F81913F=xxx;
                            UM_distinctid=xxx;
                            """)
                                .font(.system(.footnote, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(12)

                            Text("复制的格式为单行文本；请粘贴到快捷指令原有的 Cookie 文本位置。")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 12)
                    } label: {
                        Label("Cookie 填写格式", systemImage: "key.horizontal")
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 20))

                    Text("Cookie 是敏感凭据。请勿分享包含真实 Cookie 的快捷指令或截图。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .navigationTitle("天府通 Glass")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

private struct CookieFormatterCard: View {
    private enum Panel: String, Identifiable {
        case editor, result

        var id: Self { self }
    }

    @State private var input = ""
    @State private var header: String?
    @State private var missing: [String] = []
    @State private var copied = false
    @State private var panel: Panel?

    private func parse(_ text: String) {
        input = text
        let result = CookieHeaderFormatter.format(text)
        header = result.header
        missing = result.missing
        copied = false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Label("Cookie 整理", systemImage: "key")
                .font(.headline)
                .foregroundStyle(.tint)

            VStack(alignment: .leading, spacing: 6) {
                Text(statusTitle)
                    .font(.title2.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)

                Text(statusDetail)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)

            GlassEffectContainer(spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { actions }
                    VStack(alignment: .leading, spacing: 10) { actions }
                }
            }

            if header != nil {
                Button("查看整理结果") { panel = .result }
                    .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
        .tint(.indigo)
        .sheet(item: $panel) { selection in
            switch selection {
            case .editor:
                CookieEditorSheet(text: input) { parse($0) }
            case .result:
                NavigationStack {
                    ScrollView {
                        Text(header ?? "")
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                            .privacySensitive()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                    .navigationTitle("整理结果")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("完成") { panel = nil }
                        }
                    }
                }
            }
        }
    }

    private var statusTitle: String {
        if copied { return "已复制到剪贴板" }
        if header != nil { return "Cookie 已整理" }
        if !missing.isEmpty { return "请求头缺少字段" }
        return "等待粘贴请求头"
    }

    private var statusDetail: String {
        if header != nil { return "将整理后的文本粘贴到快捷指令的 Cookie 文本步骤。" }
        if !missing.isEmpty { return missing.joined(separator: "、") }
        return "在本机提取乘车快捷指令所需的 Cookie 字段。"
    }

    @ViewBuilder
    private var actions: some View {
        if let header {
            Button {
                UIPasteboard.general.setItems(
                    [[UTType.utf8PlainText.identifier: header]],
                    options: [.localOnly: true]
                )
                copied = true
            } label: {
                Label(copied ? "再次复制" : "复制 Cookie", systemImage: copied ? "checkmark" : "doc.on.doc")
            }
            .buttonStyle(.glassProminent)
        } else {
            PasteButton(payloadType: String.self) { items in
                guard let text = items.first else { return }
                parse(text)
            }
            .buttonStyle(.glass)
            .accessibilityHint("粘贴剪贴板文本并立即整理")
        }

        Button {
            panel = .editor
        } label: {
            Label(input.isEmpty ? "手动输入" : "编辑原文", systemImage: "pencil")
        }
        .buttonStyle(.glass)
    }
}

private struct CookieEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State var text: String
    let onParse: (String) -> Void

    var body: some View {
        NavigationStack {
            TextEditor(text: $text)
                .font(.system(.body, design: .monospaced))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .scrollContentBackground(.hidden)
                .padding()
                .overlay(alignment: .topLeading) {
                    if text.isEmpty {
                        Text("Cookie: TGT=…")
                            .font(.system(.body, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 21)
                            .padding(.vertical, 24)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .background(Color(uiColor: .systemBackground))
                .accessibilityLabel("Cookie 请求头文本")
                .privacySensitive()
                .navigationTitle("编辑请求头")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { dismiss() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("整理") {
                            onParse(text)
                            dismiss()
                        }
                        .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                    ToolbarItemGroup(placement: .bottomBar) {
                        PasteButton(payloadType: String.self) { items in
                            if let pasted = items.first { text = pasted }
                        }
                        Spacer()
                        Button("清空", systemImage: "trash") { text = "" }
                            .disabled(text.isEmpty)
                    }
                }
        }
    }
}
