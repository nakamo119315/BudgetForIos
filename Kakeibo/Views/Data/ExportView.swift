import SwiftUI
import UniformTypeIdentifiers

/// データエクスポート機能のUI
struct ExportView: View {
    @Bindable var viewModel: DataManagementViewModel
    @State private var selectedYear: Int = Calendar.current.component(.year, from: .now)
    @State private var selectedMonth: Int = Calendar.current.component(.month, from: .now)
    @State private var showShareSheet = false

    var body: some View {
        Form {
            // CSV エクスポート
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("CSVエクスポート")
                        .font(.headline)

                    Text("現在のフィルター条件に基づいて、支出データをCSV形式でエクスポートします。")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Button {
                        viewModel.exportToCSV()
                    } label: {
                        HStack {
                            Image(systemName: "doc.text")
                            Text("CSVをエクスポート")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isExporting)
                }
                .padding(.vertical, 4)
            }

            // PDF エクスポート
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("PDFレポートエクスポート")
                        .font(.headline)

                    Text("指定した月の支出レポートをPDF形式でエクスポートします。")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    // 年月選択
                    HStack {
                        Picker("年", selection: $selectedYear) {
                            ForEach(getYearRange(), id: \.self) { year in
                                Text("\(year)年").tag(year)
                            }
                        }
                        .pickerStyle(.menu)

                        Picker("月", selection: $selectedMonth) {
                            ForEach(1...12, id: \.self) { month in
                                Text("\(month)月").tag(month)
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    Button {
                        viewModel.exportToPDF(year: selectedYear, month: selectedMonth)
                    } label: {
                        HStack {
                            Image(systemName: "doc.richtext")
                            Text("PDFをエクスポート")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isExporting)
                }
                .padding(.vertical, 4)
            }

            // エクスポート状態
            if viewModel.isExporting {
                Section {
                    HStack {
                        ProgressView()
                        Text("エクスポート中...")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // ヒント
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Label("エクスポートのヒント", systemImage: "lightbulb")
                        .font(.headline)

                    Text("• CSVファイルは表計算ソフトで開くことができます")
                    Text("• PDFレポートにはカテゴリ別集計が含まれます")
                    Text("• エクスポート後、共有シートから保存先を選択できます")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("データエクスポート")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: viewModel.exportedFileURL) { _, newValue in
            if newValue != nil {
                showShareSheet = true
            }
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = viewModel.exportedFileURL {
                ShareSheet(items: [url])
            }
        }
    }

    // MARK: - Helper Methods

    /// 年の選択範囲を取得（過去5年から未来1年）
    private func getYearRange() -> [Int] {
        let currentYear = Calendar.current.component(.year, from: .now)
        return Array((currentYear - 5)...(currentYear + 1))
    }
}

// MARK: - Share Sheet

/// UIActivityViewControllerのSwiftUIラッパー
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // 更新不要
    }
}

#Preview {
    NavigationStack {
        ExportView(viewModel: DataManagementViewModel(modelContext: ModelContext(
            try! ModelContainer(for: Expense.self, Category.self)
        )))
    }
}
