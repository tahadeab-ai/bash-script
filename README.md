# 🤖 AI Bash Toolbox

[Repository license: MIT](LICENSE)
[![Bash syntax checks](https://github.com/tahadeab-ai/bash-script/actions/workflows/pr-validation.yml/badge.svg)](https://github.com/tahadeab-ai/bash-script/actions/workflows/pr-validation.yml)

[Bash](01_setup/env_setup.sh)

مكتبة شاملة واحترافية من سكربتات Bash الموجهة لمهندسي وباحثي الذكاء الاصطناعي (AI / Machine Learning Engineers).  
توفر الأدوات الأساسية لإعداد المشاريع، إدارة البيانات، تتبع وتدريب النماذج على عدة GPUs، المراقبة اللحظية، الصيانة، وحاويات Docker.

---

## 📑 جدول المحتويات (Table of Contents)

- [🚀 التثبيت والتهيئة](#-التثبيت-والتهيئة)
- [📖 دليل الاستخدام السريع](#-دليل-الاستخدام-السريع)
- [📁 هيكل المستودع](#-هيكل-المستودع)
- [🛠️ تفاصيل الأدوات والسكربتات](#️-تفاصيل-الأدوات-والسكربتات)
  - [01_setup: الإعداد والبيئات](#01_setup-الإعداد-والبيئات)
  - [02_data: البيانات والتحميل](#02_data-البيانات-والتحميل)
  - [03_training: التدريب المتوازي والتجارب](#03_training-التدريب-المتوازي-والتجارب)
  - [04_monitoring: مراقبة النظام والـ GPU](#04_monitoring-مراقبة-النظام-والـ-gpu)
  - [05_maintenance: النسخ الاحتياطي والصيانة](#05_maintenance-النسخ-الاحتياطي-والصيانة)
  - [06_docker: إدارة Docker و CUDA](#06_docker-إدارة-docker-و-cuda)
  - [07_utils: أدوات الفحص وتحليل السجلات](#07_utils-أدوات-الفحص-وتحليل-السجلات)
- [📝 إعداد متغيرات البيئة (.env)](#-إعداد-متغيرات-البيئة-env)
- [💡 نصيحة احترافية (Alias)](#-نصيحة-احترافية-alias)
- [🤝 المساهمة والترخيص](#-المساهمة-والترخيص)

---

## 🚀 التثبيت والتهيئة

```bash
# استنساخ المستودع
git clone https://github.com/tahadeab-ai/bash-script.git ai-bash-toolbox
cd ai-bash-toolbox

# إعطاء صلاحيات التشغيل لجميع السكربتات
chmod +x run.sh 0*/*.sh
```

---

## 📖 دليل الاستخدام السريع

يمكنك تشغيل كافة المهام عبر الواجهة الموحدة `run.sh`:

```bash
# عرض قائمة الأوامر والمساعدة
./run.sh help

# إنشاء هيكل مشروع ذكاء اصطناعي جديد
./run.sh setup my_vision_project

# مراقبة أداء كروت الشاشة لحظياً
./run.sh monitor

# فحص صحة الموارد والنظام قبل إطلاق التدريب
./run.sh health
```

---

## 📁 هيكل المستودع

```text
ai-bash-toolbox/
├── README.md                  # دليل التوثيق الشامل
├── .gitignore                 # استثناء مخلفات الكود والبيانات المؤقتة
├── run.sh                     # الواجهة المركزية الموحدة (CLI Runner)
├── 01_setup/
│   ├── setup_project.sh       # إنشاء هيكل مجلدات مشروع ML كامل
│   └── env_setup.sh           # إعداد بيئة Conda وتثبيت PyTorch / Hugging Face
├── 02_data/
│   ├── download_data.sh       # تحميل وفك حزم البيانات مع استئناف التحميل
│   └── inspect_data.sh        # فحص سريع لملفات البيانات دون فتحها
├── 03_training/
│   ├── train_parallel.sh      # توزيع التجارب بالتوازي عبر كروت الـ GPU
│   ├── experiment_manager.sh  # قراءة معاملات التجارب من CSV وحفظ أفضل النتائج
│   └── resilient_trainer.sh   # تشغيل التدريب مع إعادة المحاولة التلقائية عند الفشل
├── 04_monitoring/
│   ├── monitor_gpu.sh         # لوحة مراقبة حية لاستهلاك GPU والذاكرة والحرارة
│   └── system_health.sh       # فحص أداء CPU, RAM, Disk, والشبكة
├── 05_maintenance/
│   ├── backup_results.sh      # أرشفة النتائج محلياً والمزامنة مع خادم عبر rsync
│   └── cleanup_checkpoints.sh # تنظيف أوزان النماذج القديمة والاحتفاظ بالأفضل
├── 06_docker/
│   └── docker_manager.sh      # بناء وتشغيل الحاويات المجهزة بـ NVIDIA Container Toolkit
└── 07_utils/
    ├── api_test.sh            # اختبار واجهات OpenAI, Hugging Face, والخدمات المحلية
    └── log_analyzer.sh        # تحليل ملفات السجلات واستخراج الخسارة والدقة والأخطاء
```

---

## 🛠️ تفاصيل الأدوات والسكربتات

### 01_setup: الإعداد والبيئات
- **`setup_project.sh <project_name>`**: ينشئ هيكل مجلدات معياري (`data/`, `models/`, `configs/`, `logs/`, `checkpoints/`, `scripts/`) مع ملفات `.gitignore` و `config.yaml` و `requirements.txt`.
- **`env_setup.sh <env_name> [py_version]`**: ينشئ بيئة Conda، يحدث pip، ويثبت مكتبات البيانات الأساسية (NumPy, Pandas, Scikit-learn)، PyTorch مع CUDA، أدوات Hugging Face، وحزم التتبع (W&B, TensorBoard).

### 02_data: البيانات والتحميل
- **`download_data.sh <name> <url>`**: تحميل الملفات الكبيرة عبر `wget` مع دعم استئناف التحميل عند انقطاع الاتصال (`-c`) والفك التلقائي للملفات المضغوطة (`.tar.gz`, `.zip`, إلخ).
- **`inspect_data.sh <file>`**: تحليل سريع للملفات (عدد الأسطر، الحجم، أول وآخر الأسطر، أسماء الأعمدة للـ CSV وفحص الحقول المفقودة).

### 03_training: التدريب المتوازي والتجارب
- **`train_parallel.sh`**: يكتشف كروت الشاشة المتاحة ويوزع تجارب الـ Hyperparameter بالتوازي على عدة GPUs مع إدارة الطوابير.
- **`experiment_manager.sh <experiments.csv>`**: يقرأ جدول المعاملات (`lr`, `batch_size`, `epochs`) ويشغل التدريب ويسجل النتائج مرتبة حسب الدقة.
- **`resilient_trainer.sh [max_retries]`**: حارس تدريب ذكي؛ يعيد تشغيل التدريب تلقائياً في حال حدوث انقطاع غير متوقع مع مهلة انتظار وتسجيل لكل محاولة.

### 04_monitoring: مراقبة النظام والـ GPU
- **`monitor_gpu.sh [refresh_sec]`**: لوحة قيادة طرفية مدمجة تحدث بيانات استهلاك الذاكرة، نسبة استخدام المعالج الرسومي، درجة الحرارة، استهلاك الطاقة، والعمليات الجارية.
- **`system_health.sh`**: فحص صحة الخادم قبل إطلاق الأحمال الثقيلة، مع تحذيرات عند تجاوز عتبات الاستخدام الآمن للـ RAM والقرص الصلب.

### 05_maintenance: النسخ الاحتياطي والصيانة
- **`backup_results.sh [remote_dest]`**: أرشفة مضغوطة لمجلد النتائج مع إمكانية المزامنة البعيدة عبر `rsync` وحذف النسخ القديمة تلقائياً.
- **`cleanup_checkpoints.sh [num_to_keep] [mode]`**: تفريغ المساحة بالاحتفاظ بآخر N نقاط تفتيش (Checkpoints) أو أفضلها دقة وحذف النماذج المكررة.

### 06_docker: إدارة Docker و CUDA
- **`docker_manager.sh <build|run|shell|clean|test-gpu>`**: واجهة مبسطة لبناء الحاويات وتشغيل التدريب بداخلها مع تفعيل دعم الـ GPUs والـ Volumes وتنظيف النظام.

### 07_utils: أدوات الفحص وتحليل السجلات
- **`api_test.sh <openai|huggingface|local|health|download>`**: أدوات curl جاهزة لاختبار واجهات الذكاء الاصطناعي السحابية والمحلية والتأكد من استقرار الاتصال.
- **`log_analyzer.sh <log_file>`**: استخراج مؤشرات الأداء (Loss, Accuracy, Errors, Warnings) من ملفات سجلات التدريب دون تصفح مئات الصفحات يدوياً.

---

## 📝 إعداد متغيرات البيئة (.env)

يمكنك إنشاء ملف `.env` في جذر المشروع لحفظ المفاتيح والإعدادات:
```env
OPENAI_API_KEY=sk-...
HF_TOKEN=hf_...
DATA_DIR=./data/raw
```

---

## 💡 نصيحة احترافية (Alias)

لتشغيل الصندوق من أي مجلد على خادمك بكل سهولة، أضف هذا السطر إلى ملف `~/.bashrc`:

```bash
echo 'alias ai="~/ai-bash-toolbox/run.sh"' >> ~/.bashrc
source ~/.bashrc
```

ثم يمكنك تنفيذ المهام مباشرة:
```bash
ai setup deep_learning_nlp
ai monitor
ai health
```

---

## 🤝 المساهمة والترخيص

المشروع مفتوح المصدر ومتاح لأي تطويرات وإضافات لدعم خطوط إنتاج الذكاء الاصطناعي. نرحب بالمساهمات وتقديم Pull Requests!
