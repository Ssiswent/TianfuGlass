import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct CookieFormatterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @FocusState private var editing: Bool
    @State private var input = ""
    @State private var header: String?
    @State private var missing: [String] = []
    @State private var feedback: String?
    @State private var copied = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    SettingsGroup("请求头") {
                        Button(action: paste) {
                            SettingsRow(symbol: "clipboard", title: "粘贴并解析")
                        }
                        .buttonStyle(RowPressStyle())

                        Divider().padding(.leading, 56)

                        TextField("也可在此输入请求头", text: $input, axis: .vertical)
                            .font(.system(.footnote, design: .monospaced))
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .lineLimit(2...5)
                            .privacySensitive()
                            .focused($editing)
                            .accessibilityLabel("Cookie 请求头")
                            .padding(16)
                            .onChange(of: input) { resetResult() }

                        if !input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            Divider().padding(.leading, 56)
                            Button("解析输入", action: { parse(input) })
                                .buttonStyle(.glass)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.bottom, 12)
                        }
                    }

                    if let header {
                        SettingsGroup("结果") {
                            Button {
                                UIPasteboard.general.setItems(
                                    [[UTType.utf8PlainText.identifier: header]],
                                    options: [.localOnly: true]
                                )
                                copied = true
                            } label: {
                                SettingsRow(
                                    symbol: copied ? "checkmark" : "doc.on.doc",
                                    title: copied ? "已复制" : "复制 Cookie",
                                    detail: "粘贴到快捷指令的 Cookie 文本步骤"
                                )
                            }
                            .buttonStyle(RowPressStyle())
                        }
                    } else if let feedback {
                        SettingsGroup("结果") {
                            SettingsRow(symbol: "exclamationmark.circle", title: LocalizedStringKey(feedback), detail: missing.isEmpty ? nil : LocalizedStringKey(missing.joined(separator: "、")))
                                .accessibilityElement(children: .combine)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 16)
            }
            .scrollDismissesKeyboard(.interactively)
            .ambientScreenBackground()
            .navigationTitle("解析请求头")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }

    private func paste() {
        guard let text = UIPasteboard.general.string,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            resetResult()
            feedback = "未能读取剪贴板文本"
            return
        }
        parse(text)
    }

    private func resetResult() {
        header = nil
        missing = []
        feedback = nil
        copied = false
    }

    private func parse(_ text: String) {
        resetResult()
        let result = CookieHeaderFormatter.format(text)
        header = result.header
        missing = result.missing
        feedback = result.missing.isEmpty ? nil : "缺少有效字段"
        editing = false
    }
}
