#!/data/data/com.termux/files/usr/bin/bash

# ==========================
# Advanced Laravel + Breeze Installer for Termux
# ==========================

# --------------------------
# دالة للتحقق من الحزمة وتثبيتها إذا لم تكن موجودة
# --------------------------
check_install() {
    pkg_name=$1
    command_name=$2
    if ! command -v $command_name &> /dev/null
    then
        echo "📦 تثبيت $pkg_name..."
        pkg install -y $pkg_name
    else
        echo "✔ $pkg_name مثبت بالفعل."
    fi
}

# --------------------------
# تحديث النظام
# --------------------------
echo "🔄 تحديث الحزم الأساسية..."
pkg update && pkg upgrade -y

# --------------------------
# تثبيت الأدوات الأساسية
# --------------------------
check_install "PHP" "php"
check_install "Composer" "composer"
check_install "Git" "git"
check_install "Curl" "curl"
check_install "Unzip" "unzip"
check_install "Node.js" "node"
check_install "MariaDB" "mysqld"

# --------------------------
# إعداد قاعدة بيانات (اختياري)
# --------------------------
echo -e "\n📌 هل تريد تشغيل MariaDB الآن؟ (y/n, الافتراضي n)"
read start_db
start_db=${start_db:-n}
if [[ "$start_db" == "y" || "$start_db" == "Y" ]]; then
    echo "🚀 تشغيل MariaDB..."
    mysqld_safe -u root &
    sleep 5
fi

# --------------------------
# إنشاء مجلد المشاريع
# --------------------------
mkdir -p ~/projects
cd ~/projects

# --------------------------
# إدخال اسم المشروع
# --------------------------
while true; do
    echo -e "\n💻 أدخل اسم مشروعك الجديد (افتراضي: myapp):"
    read project_name
    project_name=${project_name:-myapp}

    if [ -d "$project_name" ]; then
        echo "⚠️ المجلد موجود مسبقًا! اختر اسمًا آخر."
    else
        break
    fi
done

# --------------------------
# إنشاء مشروع Laravel
# --------------------------
echo "🚀 إنشاء مشروع Laravel باسم: $project_name ..."
COMPOSER_MEMORY_LIMIT=-1 composer create-project laravel/laravel "$project_name"

cd "$project_name"

# --------------------------
# تهيئة البيئة
# --------------------------
cp .env.example .env

# --------------------------
# إعداد الاتصال بقاعدة البيانات (اختياري)
# --------------------------
echo -e "\n📌 هل تريد إعداد قاعدة بيانات في ملف .env؟ (y/n, الافتراضي n)"
read setup_db
setup_db=${setup_db:-n}
if [[ "$setup_db" == "y" || "$setup_db" == "Y" ]]; then
    echo "💾 أدخل اسم قاعدة البيانات (افتراضي: laravel_db):"
    read db_name
    db_name=${db_name:-laravel_db}
    echo "💾 أدخل اسم المستخدم (افتراضي: root):"
    read db_user
    db_user=${db_user:-root}
    echo "💾 أدخل كلمة المرور (افتراضي: فارغة):"
    read db_pass
    db_pass=${db_pass:-""}

    sed -i "s/DB_DATABASE=.*/DB_DATABASE=$db_name/" .env
    sed -i "s/DB_USERNAME=.*/DB_USERNAME=$db_user/" .env
    sed -i "s/DB_PASSWORD=.*/DB_PASSWORD=$db_pass/" .env
fi

php artisan key:generate

# --------------------------
# تثبيت Breeze
# --------------------------
echo -e "\n📥 تثبيت Laravel Breeze..."
composer require laravel/breeze --dev

echo "⚡ اختر نوع Breeze:"
echo "1) Blade (افتراضي)"
echo "2) Livewire"
echo "3) Vue (Inertia)"
echo "4) React (Inertia)"
read -p "اكتب رقم الخيار [1-4]: " breeze_choice

case $breeze_choice in
    2)
        php artisan breeze:install livewire
        ;;
    3)
        php artisan breeze:install vue
        ;;
    4)
        php artisan breeze:install react
        ;;
    *)
        php artisan breeze:install
        ;;
esac

# --------------------------
# تثبيت Node modules وتشغيل build
# --------------------------
echo "📦 تثبيت Node modules و build..."
npm install
npm run build

# --------------------------
# رسالة نجاح وتشغيل السيرفر
# --------------------------
echo -e "\n✅ تم تثبيت Laravel + Breeze بنجاح!"
echo "---------------------------------"
echo "لتشغيل السيرفر:"
echo "cd ~/projects/$project_name"
echo "php artisan serve --host=0.0.0.0 --port=8000"
echo "---------------------------------"
echo "لتشغيل Vite (لـ CSS/JS أثناء التطوير):"
echo "npm run dev"
echo "---------------------------------"
echo "🔹 انتهى التثبيت!"