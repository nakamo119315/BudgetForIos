import SwiftUI
import UniformTypeIdentifiers

/// データインポート機能のUI
struct ImportView: View {
    @Bindable var viewModel: DataManagementViewModel
    @State private var showFilePicker = false
    @State private var showDeleteConfirmation = false
    @State private var deleteType: DeleteType = .old

    enum DeleteType {
        case old
        case all
    }

    var body: some View {
        Form {
            // CSV インポート
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("CSVインポート")
                        .font(.headline)

                    Text("CSV形式のファイルから支出データをインポートします。")
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    Button {
                        showFilePicker = true
                    } label: {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("CSVファイルを選択")
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.isImporting)
                }
                .padding(.vertical, 4)
            }

            // CSV フォーマット説明
            Section("CSVファイルの形式") {
                VStack(alignment: .leading, spacing: 8) {
                    Text("以下の形式のCSVファイルに対応しています：")
                        .font(.caption)

                    Text("""
                    日付,金額,カテゴリ,メモ
                    2024-01-15,1200,食費,ランチ
                    2024-01-16,500,交通費,電車代
                    """)
                        .font(.system(.caption, design: .monospaced))
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)

                    Text("• 日付形式: yyyy-MM-dd, yyyy/MM/dd, yyyy年MM月dd日")
                    Text("• カテゴリ: 存在しないカテゴリの場合は未分類として登録")
                    Text("• メモ: 省略可")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            // インポート状態
            if viewModel.isImporting {
                Section {
                    HStack {
                        ProgressView()
                        Text("インポート中...")
                            .foregroundStyle(.secondary)
                    }
                }
            }

            // データ削除
            Section("データ削除") {
                Button {
                    deleteType = .old
                    showDeleteConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash")
                        Text("古いデータを削除")
                        Spacer()
                        Text("1年以上前")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .foregroundStyle(.orange)

                Button(role: .destructive) {
                    deleteType = .all
                    showDeleteConfirmation = true
                } label: {
                    HStack {
                        Image(systemName: "trash.fill")
                        Text("全データを削除")
                    }
                }
            }

            // iCloud 同期（UIのみ）
            Section("iCloud同期") {
                Toggle("iCloud同期を有効にする", isOn: $viewModel.iCloudSyncEnabled)
                    .onChange(of: viewModel.iCloudSyncEnabled) { oldValue, newValue in
                        if oldValue != newValue {
                            viewModel.toggleiCloudSync()
                        }
                    }

                Text("※ この機能はUI表示のみで、実際の同期は行われません")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("データインポート")
        .navigationBarTitleDisplayMode(.inline)
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.commaSeparatedText],
            allowsMultipleSelection: false
        ) { result in
            handleFileImport(result: result)
        }
        .confirmationDialog(
            "データ削除の確認",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("削除する", role: .destructive) {
                handleDelete()
            }
            Button("キャンセル", role: .cancel) {}
        } message: {
            if deleteType == .old {
                Text("1年以上前のデータを削除します。この操作は取り消せません。")
            } else {
                Text("全ての支出データを削除します。この操作は取り消せません。")
            }
        }
    }

    // MARK: - Helper Methods

    /// ファイルインポート処理
    private func handleFileImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }

            // セキュリティスコープ付きリソースへのアクセス開始
            guard url.startAccessingSecurityScopedResource() else {
                viewModel.alertMessage = "ファイルへのアクセスが拒否されました"
                viewModel.showAlert = true
                return
            }

            defer {
                url.stopAccessingSecurityScopedResource()
            }

            viewModel.importFromCSV(url: url)

        case .failure(let error):
            viewModel.alertMessage = "ファイル選択エラー: \(error.localizedDescription)"
            viewModel.showAlert = true
        }
    }

    /// データ削除処理
    private func handleDelete() {
        switch deleteType {
        case .old:
            let oneYearAgo = Calendar.current.date(byAdding: .year, value: -1, to: .now) ?? .now
            viewModel.deleteOldExpenses(olderThan: oneYearAgo)

        case .all:
            viewModel.deleteAllExpenses()
        }
    }
}

#Preview {
    NavigationStack {
        ImportView(viewModel: DataManagementViewModel(modelContext: ModelContext(
            try! ModelContainer(for: Expense.self, Category.self)
        )))
    }
}
