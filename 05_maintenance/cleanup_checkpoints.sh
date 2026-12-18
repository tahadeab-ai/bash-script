#!/usr/bin/env bash
# ============================================================
# cleanup_checkpoints.sh
# الغرض: الاحتفاظ بأفضل أو أحدث N نماذج، وحذف الباقي
# الاستخدام: ./cleanup_checkpoints.sh [--execute|--force|--dry-run] [num_to_keep] [mode]
# mode: "latest" (افتراضي) أو "best" (حسب الدقة)
# ملاحظة: الوضع الافتراضي هو --dry-run (معاينة فقط دون حذف فعلي)
# ============================================================

set -euo pipefail
IFS=$'\n\t'

DRY_RUN=true
POSITIONAL=()

for arg in "$@"; do
    case "$arg" in
        --execute|--force)
            DRY_RUN=false
            ;;
        --dry-run)
            DRY_RUN=true
            ;;
        -h|--help)
            echo "الاستخدام: $0 [--execute|--force|--dry-run] [num_to_keep] [mode]"
            exit 0
            ;;
        *)
            POSITIONAL+=("$arg")
            ;;
    esac
done

KEEP=${POSITIONAL[0]:-5}
MODE=${POSITIONAL[1]:-"latest"}
CKPT_DIR=${CKPT_DIR:-"./checkpoints"}

if [ -z "${CKPT_DIR}" ]; then
    echo "❌ مسار المجلد CKPT_DIR فارغ."
    exit 1
fi

if [ "$CKPT_DIR" = "/" ] || [ "$CKPT_DIR" = "${HOME:-}" ]; then
    echo "❌ مسار غير آمن: $CKPT_DIR"
    exit 1
fi

if [ ! -d "$CKPT_DIR" ]; then
    echo "❌ المجلد غير موجود: $CKPT_DIR"
    exit 1
fi

RESOLVED_DIR=$(cd -P -- "$CKPT_DIR" && pwd)
RESOLVED_HOME=""
if [ -n "${HOME:-}" ] && [ -d "${HOME}" ]; then
    RESOLVED_HOME=$(cd -P -- "${HOME}" && pwd)
fi

if [ "$RESOLVED_DIR" = "/" ] || { [ -n "$RESOLVED_HOME" ] && [ "$RESOLVED_DIR" = "$RESOLVED_HOME" ]; }; then
    echo "❌ مسار غير آمن بعد التحقق: $RESOLVED_DIR"
    exit 1
fi

delete_or_preview() {
    local target="$1"
    if [ "$DRY_RUN" = true ]; then
        echo "   [DRY-RUN] سيتم حذف: $target"
    else
        find "$target" -maxdepth 0 -type f -delete
        echo "   حذف: $target"
    fi
}

echo "======================================================"
echo "🧹 تنظيف نقاط التفتيش في: $RESOLVED_DIR"
echo "📌 الوضع: $MODE | الاحتفاظ بـ: $KEEP | معاينة فقط (dry-run): $DRY_RUN"
echo "======================================================"

TOTAL=$(find "$RESOLVED_DIR" -maxdepth 1 -type f \( -name '*.pt' -o -name '*.pth' -o -name '*.ckpt' \) | wc -l)
echo "📊 إجمالي الملفات: $TOTAL"

if [ "$TOTAL" -le "$KEEP" ]; then
    echo "✅ لا يوجد ما يُحذف. العدد أقل من الحد."
    exit 0
fi

case "$MODE" in
    latest)
        echo ""
        echo "🗑️  حذف الأقدم مع الاحتفاظ بأحدث $KEEP ملفات..."
        find "$RESOLVED_DIR" -maxdepth 1 -type f \( -name '*.pt' -o -name '*.pth' -o -name '*.ckpt' \) -printf '%T@ %p\n' | \
            sort -rn | tail -n +$((KEEP + 1)) | cut -d' ' -f2- | \
            while IFS= read -r f; do
                [ -n "$f" ] && delete_or_preview "$f"
            done
        ;;
    best)
        echo ""
        echo "🗑️  حذف الأسوأ حسب الدقة (المفترض أن الاسم يحتوي على الرقم)..."
        # ملاحظة: هذا يفترض أن اسم الملف يحتوي على الدقة مثل model_acc_0.95.pt
        find "$RESOLVED_DIR" -maxdepth 1 -type f -name '*.pt' | \
            awk -F'acc_|\\.pt' '{print $2, $0}' | \
            sort -rn | tail -n +$((KEEP + 1)) | \
            awk '{$1=""; sub(/^ /, ""); print $0}' | \
            while IFS= read -r f; do
                [ -n "$f" ] && delete_or_preview "$f"
            done
        ;;
    *)
        echo "❌ وضع غير معروف: $MODE"
        exit 1
        ;;
esac

echo ""
if [ "$DRY_RUN" = true ]; then
    echo "✅ انتهت المعاينة (--dry-run). أضف --execute أو --force للتنفيذ الفعلي."
else
    echo "✅ اكتمل التنظيف."
fi
echo "📂 الملفات المتبقية:"
find "$RESOLVED_DIR" -maxdepth 1 -type f \( -name '*.pt' -o -name '*.pth' -o -name '*.ckpt' \) -printf '   %f (%s bytes)\n' || true
