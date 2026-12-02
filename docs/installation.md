# 1.4.0-dev.2 安裝後登錄修正

安裝檔放在 `/Users/defu/Documents/AI Bopomofo/1.4.0-dev.2/`。本版保留原產品與輸入模式識別，增加啟動登錄檢查；不會自動切換輸入來源。**安裝後請保存工作並登出登入，再從系統選單選用 AI注音。** 舊宿主連線不保證能由程序重新登錄即時修復。

先驗收一般注音，再測 Brave／ChatGPT 與 F 功能。若仍不能組字或閃退，保留內建注音，不反覆重現。詳細證據、限制與步驟見 [1.4.0-dev.2 驗收紀錄](releases/1.4.0-dev.2.md)。下方舊版文件為歷史交付資訊。

# 1.4.0-dev.1 開發套件安裝

本次交付目錄為 `/Users/defu/Documents/AI Bopomofo/1.4.0-dev.1/`，提供 `.pkg` 與 `AI-Bopomofo.app`。版本為 1.4.0、建置 1401；`dev.1` 表示尚待實鍵驗收。代理不安裝、不重啟輸入法，不修改私人詞庫或偏好。請先保存工作並自行安裝，之後依驗收說明確認 F＋R、F＋U／M、孤立 ㄑ 重入、Shift＋F 與不同應用程式。

以下保留歷史版本的回退及一般操作說明；本次請使用上方開發套件目錄。

# 1.3.1 驗收與回退安裝（歷史紀錄）

本次套件位於 `/Users/defu/Documents/AI Bopomofo/1.3.1/`，含 `AI-Bopomofo-1.3.1.pkg` 與 App ZIP；尚未建立 GitHub Release。從 2.0.0 開發版回到 1.x 時，使用本次明確允許回退 app 版本的 pkg。此選項只套用到 AI-Bopomofo.app，不包含私人詞庫、偏好或任何系統設定重置腳本。

安裝前請依下列一般步驟保留 app／詞庫備份、切到 ABC。已安裝程序不會由開發代理停止；安裝後請自行保存工作並登出登入，以確保使用新檔。2.0.0 卡片資料不在本次套件轉換範圍；需要保留卡片編輯內容時，先在原版匯出備份。安裝後依 [1.3.1 驗收清單](releases/1.3.1.md) 測試。

以下保留 1.3.0 的正式下載位置與一般操作；本次請使用上方的 1.3.1 本機套件。

# 1.3.0 安裝

適用於 Apple Silicon 與 Intel Mac；基本功能部署目標為 macOS 13 以上，舊系統相容性尚待實測。Apple 模型功能另外需要 macOS 26 以上及可用的 Apple Intelligence。建議朋友先保留原有輸入法作為備用。

## 下載與核對

從 [1.3.0 Release](https://github.com/edwardhome/AI-Bopomofo/releases/tag/v1.3.0) 下載：

- `AI-Bopomofo-1.3.0.pkg`：一般安裝，固定安裝到 `/Library/Input Methods/AI-Bopomofo.app`。
- `AI-Bopomofo-1.3.0.zip`：app 備用封裝，僅在選擇使用者層安裝時使用。
- `checksums.txt`：下載檔案 SHA-256 校驗。
- `SOURCE-COMMIT.txt`：本次套件對應的原始碼提交。

若已下載兩個安裝封裝，可在相同資料夾執行 `shasum -a 256 -c checksums.txt`；只下載 pkg 時，核對校驗檔中該 pkg 的一列即可，未下載的 zip 不會通過檔案存在檢查。

本版 app 使用 ad-hoc 簽章，pkg 未以 Developer ID 簽署，亦未經 Apple 公證。若 macOS 阻擋，先確認下載來源與校驗值，再依 [Apple 官方說明](https://support.apple.com/en-gb/102445)從「系統設定 → 隱私權與安全性」針對該套件選擇「仍要打開」，並自行完成系統驗證。不要關閉整體 Gatekeeper、SIP，或使用全域略過檢查指令。

## 一般安裝

1. 若已有 AI注音，先切換其他輸入法，備份現有 app、偏好與使用者詞庫；不要同時保留系統層與使用者層兩份 AI-Bopomofo.app。
2. 開啟 pkg，依 macOS 提示核准安裝到原系統位置。首次安裝後，先保存工作並登出再登入。
3. 在「系統設定 → 鍵盤 → 文字輸入 → 編輯 → 加入輸入方式」加入「AI注音輸入法」，並從選單列選取。
4. 在「偏好設定 → F 分層」開啟「長按 F 輸入數字／符號」。再到「隱私權與安全性 → 輸入監控」加入並允許 `/Library/Input Methods/AI-Bopomofo.app`，依系統提示結束並重新打開。
5. **重啟後先切到 US／ABC 等既有輸入來源，再切回 AI注音。** 只看到來源名稱被選取，不保證重啟後的連線已恢復；若仍無法組字，保存工作後登出再登入。
6. 要使用中文逗號，取消勾選第一層選單「使用半形標點符號」；此時 Shift＋逗號輸出「，」。要使用 Shift＋字母英文組字，在「偏好設定 → F 分層」開啟同名選項。
7. 在「AI注音輸入法偏好設定 → F 分層 → F 長按等待時間」選擇 100～1000 毫秒，每格 25 毫秒；未設定時預設 150 毫秒；既有個人設定保留。詳見 [F 設定與驗收](quick-symbols.md)。
8. 按住 F 超過設定門檻後，依序按 Y、U、I，應顯示 789；維持 F 按住再長按退格，應連續刪至空白。再按 R、放開 F，應送出 `+`。刪除範圍是目前組字，要刪除文件原有內容請先放開 F。
9. 試注音組字、雙擊 Shift 來回切換，以及長按 F＋R 輸出 `+` 後放開退出。對照[測試清單](testing.md)。

ad-hoc 版本每次程式更新，舊的輸入監控項目可能不再符合新版簽章。若 F 失效，透過系統設定移除舊 AI-Bopomofo.app 項目，再重新加入目前安裝的 app；僅切換開關不一定更新簽章。由使用者完成系統驗證，不修改權限資料庫。

## MacBook Air 與 Kanata

同一個通用 pkg 即可用於 MacBook Air。先備份該機器的 Kanata 設定與自動啟動設定，再停用 Kanata，避免兩套 F 分層同時處理按鍵。確認 AI注音的注音、英文、F 分層及常用應用正常後，再依 Kanata 原本的安裝方式解除安裝。

Homebrew、手動執行檔與 launchd 的移除方式不同；先確認目標 Mac 的安裝來源，不套用猜測的服務名稱或刪除路徑。保留設定備份以便復原。AI注音安裝程式不會安裝、設定或移除 Kanata，也不依賴 Kanata 執行 F 分層。

## 使用者層安裝（替代方式）

若不要使用 pkg，可在原始碼目錄執行 `scripts/install-debug.sh /絕對路徑/AI-Bopomofo.app`，把已解壓的 app 安裝到 `~/Library/Input Methods/AI-Bopomofo.app`。腳本會驗證 bundle，遇到既有系統層安裝或同名使用者層安裝時拒絕覆寫。兩種安裝方式擇一，不要同時安裝兩份。

## 保留資料解除安裝

先切到其他輸入法並從鍵盤設定移除 AI注音。系統層安裝可將 `/Library/Input Methods/AI-Bopomofo.app` 移到垃圾桶並完成系統驗證；不要移除原版 McBopomofo.app。使用者層可執行 `scripts/uninstall-debug.sh`，腳本把 app 移到備份位置。

保留 `~/Library/Application Support/AI-Bopomofo`、使用者指定的詞庫位置，以及 `org.aibopomofo.inputmethod.AIBopomofo` 偏好，可保留個人設定與詞彙。完成後登出再登入。
