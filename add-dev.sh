#!/bin/bash

# Konfigurasi
USERNAME="fiqihqoin"
REPO="plus-apigateway"
ORG="Qoin-Digital-Indonesia"
PERMISSION="push"

echo "--- 🔍 GitHub CLI Diagnostic ---"

# 1. Cek User yang sedang login di CLI
ME=$(gh api user --jq '.login')
echo "Logged in as : $ME"

# 2. Cek Role kamu di repository tersebut
MY_ROLE=$(gh api repos/$ORG/$REPO/collaborators/$ME/permission --jq '.permission' 2>/dev/null)

if [ -z "$MY_ROLE" ]; then
    echo "Access Status : ❌ TIDAK MEMILIKI AKSES (atau Repo tidak ditemukan)"
else
    echo "Access Status : ✅ OK (Role kamu: $MY_ROLE)"
fi

echo "---------------------------------"

# Validasi Admin: Hanya Role 'admin' yang bisa mengundang orang lain
if [ "$MY_ROLE" != "admin" ]; then
    echo "❌ ERROR: Kamu (user: $ME) memiliki role '$MY_ROLE'."
    echo "   Hanya user dengan role 'admin' yang bisa menambah kolaborator."
    exit 1
fi

echo "Checking status for $USERNAME in $ORG/$REPO..."

# 3. Cek apakah sudah jadi Kolaborator
IS_COLLABORATOR=$(gh api repos/$ORG/$REPO/collaborators --jq ".[] | select(.login == \"$USERNAME\") | .login")

if [ "$IS_COLLABORATOR" == "$USERNAME" ]; then
    echo "✅ $USERNAME sudah jadi kolaborator. Skip."
    exit 0
fi

# 4. Cek apakah undangan sedang Pending
IS_PENDING=$(gh api repos/$ORG/$REPO/invitations --jq ".[] | select(.invitee.login == \"$USERNAME\") | .invitee.login")

if [ "$IS_PENDING" == "$USERNAME" ]; then
    echo "⏳ Undangan untuk $USERNAME sudah pending. Skip."
    exit 0
fi

# 5. Kirim Undangan
echo "🚀 Mengirim undangan untuk $USERNAME..."
RESPONSE=$(gh api --method PUT "/repos/$ORG/$REPO/collaborators/$USERNAME" -f permission="$PERMISSION" 2>&1)

if [[ $? -eq 0 ]]; then
    echo "🎉 Berhasil! $USERNAME diundang dengan akses $PERMISSION."
else
    echo "❌ Gagal: $RESPONSE"
fi
