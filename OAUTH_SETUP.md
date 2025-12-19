# ソーシャルログイン（OAuth）セットアップガイド

このアプリでは、Google、Apple、Facebook、Microsoftの4つのソーシャルログインに対応しています。

## 前提条件

- Supabaseプロジェクトが作成済みであること
- 各プロバイダーの開発者アカウントを持っていること

---

## 1. Google OAuth設定

### 1.1 Google Cloud Consoleでの設定

1. [Google Cloud Console](https://console.cloud.google.com/)にアクセス
2. プロジェクトを作成または選択
3. 「APIとサービス」→「認証情報」へ移動
4. 「認証情報を作成」→「OAuthクライアントID」を選択
5. アプリケーションの種類を選択:
   - **iOS**: iOSアプリケーション
   - **Android**: Androidアプリケーション
   - **Web**: Webアプリケーション（開発用）

6. **承認済みのリダイレクトURI**に以下を追加:
   ```
   https://<your-project-ref>.supabase.co/auth/v1/callback
   ```

7. クライアントIDとクライアントシークレットをコピー

### 1.2 Supabaseでの設定

1. Supabaseダッシュボードにログイン
2. 「Authentication」→「Providers」→「Google」を選択
3. 「Enable Sign in with Google」をON
4. Google Cloud Consoleで取得した情報を入力:
   - **Client ID**: `<your-client-id>`
   - **Client Secret**: `<your-client-secret>`
5. 保存

---

## 2. Apple OAuth設定

### 2.1 Apple Developer Consoleでの設定

1. [Apple Developer](https://developer.apple.com/)にログイン
2. 「Certificates, Identifiers & Profiles」へ移動
3. 「Identifiers」→「+」ボタンをクリック
4. 「App IDs」を選択して続行
5. 「Sign in with Apple」を有効化
6. Service IDを作成:
   - 「Identifiers」→「+」→「Services IDs」
   - 「Sign in with Apple」を有効化
   - 「Configure」をクリック
   - **Return URLs**に以下を追加:
     ```
     https://<your-project-ref>.supabase.co/auth/v1/callback
     ```

7. Keyを作成:
   - 「Keys」→「+」ボタン
   - 「Sign in with Apple」を有効化
   - Keyをダウンロード（.p8ファイル）

### 2.2 Supabaseでの設定

1. Supabaseダッシュボードで「Authentication」→「Providers」→「Apple」を選択
2. 「Enable Sign in with Apple」をON
3. Apple Developer Consoleで取得した情報を入力:
   - **Services ID**: `<your-services-id>`
   - **Team ID**: `<your-team-id>`
   - **Key ID**: `<your-key-id>`
   - **Private Key**: `.p8ファイルの内容`
5. 保存

---

## 3. Facebook OAuth設定

### 3.1 Facebook Developers Consoleでの設定

1. [Facebook for Developers](https://developers.facebook.com/)にログイン
2. 「マイアプリ」→「アプリを作成」
3. アプリタイプを選択（「消費者」を推奨）
4. アプリ名を入力して作成
5. 「Facebookログイン」を追加
6. 「設定」→「ベーシック」でアプリIDとapp secretをコピー
7. 「Facebookログイン」→「設定」へ移動
8. **有効なOAuthリダイレクトURI**に以下を追加:
   ```
   https://<your-project-ref>.supabase.co/auth/v1/callback
   ```

### 3.2 Supabaseでの設定

1. Supabaseダッシュボードで「Authentication」→「Providers」→「Facebook」を選択
2. 「Enable Sign in with Facebook」をON
3. Facebook Developersで取得した情報を入力:
   - **Facebook Client ID**: `<your-app-id>`
   - **Facebook Secret**: `<your-app-secret>`
4. 保存

---

## 4. Microsoft (Azure AD) OAuth設定

### 4.1 Azure Portalでの設定

1. [Azure Portal](https://portal.azure.com/)にログイン
2. 「Azure Active Directory」→「アプリの登録」→「新規登録」
3. アプリケーション名を入力
4. **リダイレクトURI**に以下を追加:
   - プラットフォーム: Web
   - URI: `https://<your-project-ref>.supabase.co/auth/v1/callback`
5. 登録後、「概要」ページで以下をコピー:
   - **アプリケーション (クライアント) ID**
   - **ディレクトリ (テナント) ID**
6. 「証明書とシークレット」→「新しいクライアントシークレット」を作成
7. シークレットの値をコピー

### 4.2 Supabaseでの設定

1. Supabaseダッシュボードで「Authentication」→「Providers」→「Azure」を選択
2. 「Enable Sign in with Azure」をON
3. Azure Portalで取得した情報を入力:
   - **Azure Client ID**: `<your-client-id>`
   - **Azure Secret**: `<your-client-secret>`
   - **Azure Tenant**: `<your-tenant-id>` または `common`（個人アカウント用）
4. 保存

---

## 5. モバイルアプリでのディープリンク設定

### 5.1 iOS設定

`ios/Runner/Info.plist`に以下を追加:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>io.supabase.motor-mentain</string>
    </array>
  </dict>
</array>
```

### 5.2 Android設定

`android/app/src/main/AndroidManifest.xml`の`<activity>`タグ内に以下を追加:

```xml
<intent-filter>
  <action android:name="android.intent.action.VIEW" />
  <category android:name="android.intent.category.DEFAULT" />
  <category android:name="android.intent.category.BROWSABLE" />
  <data
    android:scheme="io.supabase.motor-mentain"
    android:host="login-callback" />
</intent-filter>
```

---

## 6. 認証フローの処理

アプリ起動時にディープリンクを処理するコードは既に実装済みです（`main.dart`と`app_router.dart`）。

OAuth認証の流れ:
1. ユーザーがソーシャルログインボタンをタップ
2. ブラウザが開き、各プロバイダーの認証画面が表示
3. ユーザーが認証を許可
4. ディープリンク経由でアプリに戻る
5. Supabaseが自動的にセッションを作成
6. `authStateProvider`が変更を検知してホーム画面へリダイレクト

---

## 7. テスト方法

1. 各プロバイダーの設定を完了
2. アプリをビルドして実機で実行
3. ログイン画面でソーシャルログインボタンをタップ
4. ブラウザで認証を完了
5. アプリに戻ってログインが成功することを確認

---

## トラブルシューティング

### Google認証が失敗する
- リダイレクトURIが正しく設定されているか確認
- Google Cloud ConsoleでOAuth同意画面が設定されているか確認

### Apple認証が失敗する
- Service IDとReturn URLsが正しく設定されているか確認
- .p8ファイルの内容が正しくコピーされているか確認

### Facebook認証が失敗する
- アプリがライブモードになっているか確認（開発モードではテストユーザーのみログイン可能）
- リダイレクトURIが正しく設定されているか確認

### ディープリンクが動作しない
- iOS: `Info.plist`のURLスキームが正しいか確認
- Android: `AndroidManifest.xml`のintent-filterが正しいか確認
- リダイレクトURIのスキームが一致しているか確認

---

## 参考リンク

- [Supabase Auth Documentation](https://supabase.com/docs/guides/auth)
- [Google OAuth Documentation](https://developers.google.com/identity/protocols/oauth2)
- [Apple Sign In Documentation](https://developer.apple.com/sign-in-with-apple/)
- [Facebook Login Documentation](https://developers.facebook.com/docs/facebook-login)
- [Microsoft Identity Platform](https://docs.microsoft.com/en-us/azure/active-directory/develop/)
