#!/bin/bash

# ==============================
# KHAI BÁO ĐƯỜNG DẪN
# ==============================

PROJECT_DIR="$HOME/student_backup_system"
DATA_DIR="$PROJECT_DIR/data"
BACKUP_DIR="$PROJECT_DIR/backups"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/backup.log"

# ==============================
# TẠO THƯ MỤC NẾU CHƯA TỒN TẠI
# ==============================

mkdir -p "$BACKUP_DIR"
mkdir -p "$LOG_DIR"

# ==============================
# HÀM KIỂM TRA INTERNET
# ==============================

check_internet() {
    ping -c 1 google.com > /dev/null 2>&1

    if [ $? -eq 0 ]; then
        echo -e "\e[32m[OK] Internet Connected\e[0m"
    else
        echo -e "\e[31m[ERROR] No Internet Connection\e[0m"
    fi
}

# ==============================
# HÀM BACKUP DỮ LIỆU
# ==============================

backup_data() {

    TIMESTAMP=$(date +"%Y-%m-%d_%H-%M-%S")

    BACKUP_FILE="backup_$TIMESTAMP.tar.gz"

    tar -czf "$BACKUP_DIR/$BACKUP_FILE" "$DATA_DIR"

    echo "[$(date)] Backup completed: $BACKUP_FILE" >> "$LOG_FILE"

    echo -e "\e[32mBackup thành công!\e[0m"

    # BONUS: Chỉ giữ lại 5 file backup mới nhất
    ls -t "$BACKUP_DIR"/*.tar.gz | tail -n +6 | xargs rm -f 2>/dev/null

    # BONUS: Tự động push GitHub
    cd "$PROJECT_DIR"

    git add .
    git commit -m "Auto backup: $TIMESTAMP"

    git push origin main 2>/dev/null
}

# ==============================
# MENU
# ==============================

while true
do
    echo "=============================="
    echo -e "\e[36m STUDENT BACKUP SYSTEM \e[0m"
    echo "=============================="
    echo "1. Backup dữ liệu"
    echo "2. Xem danh sách backup"
    echo "3. Xem log"
    echo "4. Kiểm tra Internet"
    echo "5. Thoát"
    echo "=============================="

    read -p "Chọn chức năng: " choice

    case $choice in

        1)
            backup_data
            ;;

        2)
            ls -lh "$BACKUP_DIR"
            ;;

        3)
            cat "$LOG_FILE"
            ;;

        4)
            check_internet
            ;;

        5)
            echo "Thoát chương trình..."
            break
            ;;

        *)
            echo -e "\e[31mLựa chọn không hợp lệ!\e[0m"
            ;;
    esac

done
