# 后庄學扶遊樂園

苗栗縣頭份市后庄國民小學｜1–6 年級｜校園風格

## 網站原型
目前首頁為可互動的靜態展示原型，含年級選擇、國語／數學／英語示範題與答題解析。

## 尚未啟用
- 正式學生／教師登入
- Supabase 雲端資料庫
- 學生作答紀錄雲端保存
- 教師管理後台與正式題庫
- 個資告知、資料保存政策及完整權限測試

示範題僅供測試互動，不代表已按各年級課綱審定。正式使用前須由學校教師審題。

## GitHub Pages
Repository Settings → Pages → Build and deployment → Deploy from a branch → Branch: main → Folder: /(root) → Save。

網站網址格式：https://chunyulai0225gocode.github.io/hozhuang-learning-park/

## 雲端資料庫
正式上線前由學校指定管理者建立 Supabase 專案、執行 supabase/schema.sql、設定登入與 RLS，並完成權限測試。前端只能使用 publishable/anon key；絕不可公開 service_role/secret key。

不要將學生名冊、個資、密碼或未授權教材提交至公開 Repository。