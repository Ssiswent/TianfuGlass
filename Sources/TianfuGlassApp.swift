import SwiftUI
import UIKit

@main
struct TianfuGlassApp: App {
    var body: some Scene {
        WindowGroup {
            TianfuGlassHomeView()
        }
    }
}

private struct TianfuGlassHomeView: View {
    @State private var showsFormatter = false

    private var version: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    SettingsGroup("乘车码") {
                        NavigationLink {
                            ShortcutSetupView()
                        } label: {
                            SettingsRow(symbol: "bolt", title: "快捷指令设置", detail: "配置乘车码动作和 Cookie 更新提示", chevron: true)
                        }
                        .buttonStyle(RowPressStyle())
                    }

                    SettingsGroup("Cookie") {
                        Button {
                            showsFormatter = true
                        } label: {
                            SettingsRow(symbol: "clipboard", title: "解析请求头", detail: "在本机提取快捷指令所需字段", chevron: true)
                        }
                        .buttonStyle(RowPressStyle())

                        Divider().padding(.leading, 56)

                        NavigationLink {
                            CookieFormatView()
                        } label: {
                            SettingsRow(symbol: "key.horizontal", title: "填写格式", chevron: true)
                        }
                        .buttonStyle(RowPressStyle())
                    }

                    SettingsGroup("关于") {
                        SettingsRow(symbol: "info.circle", title: "版本", value: version)
                            .accessibilityElement(children: .combine)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 4)
                .padding(.bottom, 16)
            }
            .navigationTitle("天府通 Glass")
            .navigationBarTitleDisplayMode(.large)
            .scrollEdgeEffectStyle(.soft, for: .top)
            .ambientScreenBackground()
            .sheet(isPresented: $showsFormatter) {
                CookieFormatterSheet()
            }
        }
    }
}

private struct ShortcutSetupView: View {
    private let steps = [
        "在已有的天府通快捷指令中，将 Cookie 文本替换为有效值。",
        "在「如果 字典值 有任何值」的成功分支中，添加「显示天府通乘车码」。",
        "将「乘车码内容」选为「字典值」，开启「运行时显示」。",
        "在「否则」分支中添加「提示更新 Cookie」。"
    ]

    var body: some View {
        ScrollView {
            SettingsGroup("配置步骤") {
                ForEach(steps.indices, id: \.self) { index in
                    if index > 0 { Divider().padding(.leading, 56) }
                    SettingsRow(symbol: "\(index + 1).circle", title: LocalizedStringKey(steps[index]))
                }
            }
            .padding(16)
        }
        .navigationTitle("快捷指令设置")
        .navigationBarTitleDisplayMode(.inline)
        .ambientScreenBackground()
    }
}

private struct CookieFormatView: View {
    @State private var copied = false

    private var entries: [String] { CookieHeaderFormatter.names.map { "\($0)=xxx;" } }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                SettingsGroup("格式示例") {
                    Text(entries.joined(separator: "\n"))
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)

                    Divider().padding(.leading, 56)

                    Button {
                        UIPasteboard.general.string = entries.joined(separator: " ")
                        copied = true
                    } label: {
                        SettingsRow(symbol: copied ? "checkmark" : "doc.on.doc", title: copied ? "已复制" : "复制格式")
                    }
                    .buttonStyle(RowPressStyle())
                }

                Text("请将各项 xxx 替换为有效值，并将单行 Cookie 粘贴到快捷指令。请勿分享真实凭据。")
                    .font(.footnote)
                    .foregroundStyle(.ambientSecondary)
                    .padding(.horizontal, 16)
            }
            .padding(16)
        }
        .navigationTitle("Cookie 填写格式")
        .navigationBarTitleDisplayMode(.inline)
        .ambientScreenBackground()
    }
}
