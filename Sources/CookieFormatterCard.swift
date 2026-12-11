import SwiftUI
import UIKit
import UniformTypeIdentifiers

struct CookieFormatterCard: View {
    @State private var input = ""
    @State private var header: String?
    @State private var feedback: String?
    @State private var copied = false

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            Label("解析 Cookie", systemImage: "text.badge.checkmark")
                .font(.headline)

            Text("粘贴 Cookie 请求头，提取快捷指令所需字段。")
                .font(.subheadline)
                .foregroundStyle(.secondary)

            GlassEffectContainer(spacing: 8) {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 10) { actions }
                    VStack(alignment: .leading, spacing: 10) { actions }
                }
                .font(.subheadline)
            }

            if let feedback {
                Text(feedback)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            DisclosureGroup("手动输入") {
                TextField("Cookie: TGT=…", text: $input, axis: .vertical)
                    .font(.system(.footnote, design: .monospaced))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .lineLimit(3...6)
                    .privacySensitive()
                    .padding(12)
                    .background(Color.primary.opacity(0.05), in: .rect(cornerRadius: 12))
                    .onChange(of: input) {
                        header = nil
                        feedback = nil
                        copied = false
                    }

                Button("解析") { parse(input) }
                    .buttonStyle(.glass)
                    .disabled(input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .padding(.top, 6)
            }
            .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .glassEffect(.regular, in: .rect(cornerRadius: 22))
    }

    @ViewBuilder
    private var actions: some View {
        Button {
            guard let text = UIPasteboard.general.string,
                  !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                feedback = "未能读取剪贴板文本，也可以手动输入。"
                return
            }
            parse(text)
        } label: {
            Label("粘贴并解析", systemImage: "clipboard")
        }
        .buttonStyle(.glass)

        if let header {
            Button {
                UIPasteboard.general.setItems(
                    [[UTType.utf8PlainText.identifier: header]],
                    options: [.localOnly: true]
                )
                copied = true
            } label: {
                Label(copied ? "已复制" : "复制 Cookie", systemImage: copied ? "checkmark" : "doc.on.doc")
            }
            .buttonStyle(.glass)
        }
    }

    private func parse(_ text: String) {
        let result = CookieHeaderFormatter.format(text)
        header = result.header
        feedback = result.missing.isEmpty ? nil : "缺少有效字段：\(result.missing.joined(separator: "、"))"
        copied = false
    }
}
