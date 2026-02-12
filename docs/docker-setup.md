# Docker 導入ガイド

## 概要

WSL2環境にDocker Engineをインストールし、CLI/TUIでコンテナ管理を行うための手順です。

## 前提条件

- WSL2 Ubuntu 24.04
- インターネット接続
- sudo権限

## インストール手順

### 1. 既存パッケージの削除

```bash
sudo apt-get remove -y docker docker-engine docker.io containerd runc 2>/dev/null || true
```

### 2. 必要パッケージのインストール

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
```

### 3. Docker GPGキーの追加

```bash
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

### 4. Dockerリポジトリの追加

```bash
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
```

### 5. Docker Engineのインストール

```bash
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

### 6. ユーザー権限の設定

```bash
# dockerグループに現在のユーザーを追加
sudo usermod -aG docker $USER
```

### 7. Dockerサービスの起動

```bash
sudo service docker start
```

### 8. 動作確認

```bash
# バージョン確認
docker --version

# Hello Worldコンテナ実行
sudo docker run hello-world
```

**重要**: 権限を反映するため、以下を実行：
```bash
newgrp docker
```
または、WSLを再起動してください。

## WSL2自動起動設定

`.zshrc`に以下を追加（`install.sh`で自動設定済み）：

```bash
# --- Docker自動起動 (WSL2) ---
if grep -qi microsoft /proc/version 2>/dev/null && command -v service >/dev/null 2>&1; then
    if ! service docker status >/dev/null 2>&1; then
        sudo service docker start >/dev/null 2>&1
    fi
fi
```

## インストール済みコンポーネント

バージョン定義は `versions.env` で一元管理し、ドキュメントは以下を参照してください。

- [Tool Versions](./versions.md)

## 基本的な使い方

### Dockerコマンド

```bash
# イメージ一覧
docker images

# コンテナ一覧（実行中）
docker ps

# コンテナ一覧（全て）
docker ps -a

# コンテナ起動
docker run -d --name my-container nginx

# コンテナ停止
docker stop my-container

# コンテナ削除
docker rm my-container

# イメージ削除
docker rmi nginx
```

### Docker Compose

```bash
# compose.yamlがあるディレクトリで
docker compose up -d      # 起動
docker compose down       # 停止・削除
docker compose logs -f    # ログ確認
docker compose ps         # コンテナ一覧
```

### Oxker (Docker TUI)

```bash
# Oxker起動
oxker

# またはエイリアス
d
```

**Oxker操作**:
- `j`/`k`: 上下移動
- `Enter`: コンテナ詳細
- `l`: ログ表示
- `s`: 起動/停止
- `r`: 再起動
- `d`: 削除
- `q`: 終了

## 使用例

### Nginxコンテナ起動

```bash
docker run -d -p 8080:80 --name web-server nginx
# http://localhost:8080 でアクセス可能
```

### PostgreSQLコンテナ起動

```bash
docker run -d \
  --name postgres-db \
  -e POSTGRES_PASSWORD=mysecretpassword \
  -p 5432:5432 \
  postgres
```

### Docker Composeでアプリケーション起動

`compose.yaml`:
```yaml
services:
  web:
    image: nginx
    ports:
      - "8080:80"
  
  db:
    image: postgres
    environment:
      POSTGRES_PASSWORD: example
```

```bash
docker compose up -d
```

## トラブルシューティング

### エラー: permission denied

```
permission denied while trying to connect to the docker API
```

**原因**: dockerグループ権限が反映されていない

**解決方法**:
```bash
# 方法1: グループを切り替え
newgrp docker

# 方法2: WSL再起動
# PowerShellで
wsl --shutdown
# その後WSL再起動
```

### エラー: Cannot connect to the Docker daemon

```
Cannot connect to the Docker daemon at unix:///var/run/docker.sock
```

**原因**: Dockerサービスが起動していない

**解決方法**:
```bash
sudo service docker start
```

### 自動起動が動作しない

**原因**: `.zshrc`の設定が反映されていない

**解決方法**:
```bash
source ~/.zshrc
```

## セキュリティ注意事項

### 1. Dockerグループ権限
- dockerグループのユーザーはroot同等の権限を持ちます
- 信頼できるユーザーのみ追加してください

### 2. イメージの信頼性
- 公式イメージまたは信頼できるソースのみ使用
- Docker Hubで評価・ダウンロード数を確認

### 3. ネットワーク露出
- 必要なポートのみ公開（`-p`オプション）
- 本番環境では適切なファイアウォール設定

### 4. リソース制限
- メモリ・CPU制限を適切に設定
```bash
docker run -m 512m --cpus=1 nginx
```

### 5. 定期的なメンテナンス
```bash
# 未使用イメージ削除
docker image prune -a

# 未使用ボリューム削除
docker volume prune

# システム全体クリーンアップ
docker system prune -a
```

## 参考リンク

- [Docker公式ドキュメント](https://docs.docker.com/)
- [Docker Hub](https://hub.docker.com/)
- [Oxker GitHub](https://github.com/mrjackwills/oxker)

---

**次のステップ**: [Helix エディター設定](./helix-setup.md) | [開発環境全体](../README.md)
