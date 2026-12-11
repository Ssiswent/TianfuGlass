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
    @Environment(\.colorScheme) private var colorScheme
    @State private var exampleCopied = false
    @State private var setupExpanded = false
    @State private var exampleExpanded = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: "tram.fill")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundStyle(.primary)
                            .frame(width: 56, height: 56)
                            .glassEffect(.regular.tint(.teal.opacity(0.24)))

                        VStack(alignment: .leading, spacing: 4) {
                            Text("天府通乘车码")
                                .font(.title2.weight(.semibold))
                            Text("配置快捷指令后，即可直接显示乘车二维码。")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.vertical, 10)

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
                    .glassEffect(.regular, in: .rect(cornerRadius: 22))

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
                    .glassEffect(.regular, in: .rect(cornerRadius: 22))

                    Text("Cookie 是敏感凭据。请勿分享包含真实 Cookie 的快捷指令或截图。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
                .padding(.bottom, 28)
            }
            .background {
                LinearGradient(
                    colors: [
                        .teal.opacity(colorScheme == .dark ? 0.36 : 0.26),
                        .blue.opacity(colorScheme == .dark ? 0.24 : 0.13),
                        Color(uiColor: .systemBackground)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .background(Color(uiColor: .systemBackground))
                .ignoresSafeArea()
            }
            .navigationTitle("天府通 Glass")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct CookieFormatterCard: View {
    @State private var input = ""
    @State private var header: String?
    @State private var missing: [String] = []
    @State private var copied = false
    @State private var resultExpanded = false
    @FocusState private var editing: Bool

    private func replaceInput(_ text: String) {
        input = text
        header = nil
        missing = []
        copied = false
        resultExpanded = false
    }

    private func parse() {
        let result = CookieHeaderFormatter.format(input)
        header = result.header
        missing = result.missing
        copied = false
        resultExpanded = false
        editing = false
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Label("解析 Cookie", systemImage: "text.badge.checkmark")
                .font(.headline)

            Text("粘贴 Cookie 请求头。解析在本机完成。")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            TextEditor(text: Binding(get: { input }, set: replaceInput))
                .font(.system(.footnote, design: .monospaced))
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .scrollContentBackground(.hidden)
                .frame(height: 110)
                .padding(10)
                .overlay(alignment: .topLeading) {
                    if input.isEmpty {
                        Text("Cookie: TGT=…")
                            .font(.system(.footnote, design: .monospaced))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 15)
                            .padding(.vertical, 18)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .accessibilityLabel("Cookie 请求头文本")
                .privacySensitive()
                .focused($editing)
                .glassEffect(
                    .regular.tint(.teal.opacity(editing ? 0.18 : 0)).interactive(),
                    in: .rect(cornerRadius: 24)
                )

            GlassEffectContainer(spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { editorActions }
                    VStack(alignment: .leading, spacing: 10) { editorActions }
                }
            }

            if let header {
                Label("解析成功", systemImage: "checkmark.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.green)

                Button {
                    UIPasteboard.general.setItems(
                        [[UTType.utf8PlainText.identifier: header]],
                        options: [.localOnly: true]
                    )
                    copied = true
                } label: {
                    Label(copied ? "已复制" : "复制 Cookie", systemImage: copied ? "checkmark" : "doc.on.doc")
                }
                .buttonStyle(.glassProminent)
                .tint(.teal)

                DisclosureGroup("查看完整 Cookie", isExpanded: $resultExpanded) {
                    Text(header)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .privacySensitive()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                }
                .font(.subheadline)
            } else if !missing.isEmpty {
                Label("缺少有效字段", systemImage: "exclamationmark.circle")
                    .font(.subheadline.weight(.semibold))
                Text(missing.joined(separator: "、"))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var editorActions: some View {
        PasteButton(payloadType: String.self) { items in
            guard let text = items.first else { return }
            replaceInput(text)
            parse()
        }
        .buttonStyle(.glassProminent)
        .tint(.teal)
        .accessibilityHint("粘贴剪贴板文本并立即解析")

        if !input.isEmpty {
            Button("解析文本", action: parse)
                .buttonStyle(.glass)
                .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

            Button {
                replaceInput("")
            } label: {
                Label("清空", systemImage: "xmark")
                    .labelStyle(.iconOnly)
            }
            .buttonStyle(.glass)
        }
    }
}
