# KEL5 SOKA - Task Scheduling Metaheuristik di CloudSim

Simulasi penjadwalan task cloud memakai dua algoritma metaheuristik, **Artificial Bee Colony (ABC)** dan **Cuckoo Search (CS)**, di **CloudSim 7.0.1**. Beban kerja diambil dari dataset **GoCJ (Google Cloud Jobs)** berukuran 100 sampai 1000 task.

**Kelompok 5 - Sistem Operasi dan Komputasi Awan (SOKA)**

## Daftar isi

1. [Ringkasan](#1-ringkasan)
2. [Struktur repository](#2-struktur-repository)
3. [Infrastruktur simulasi](#3-infrastruktur-simulasi)
4. [Dataset dan parameter eksperimen](#4-dataset-dan-parameter-eksperimen)
5. [Cara menjalankan](#5-cara-menjalankan)
6. [Algoritma](#6-algoritma)
7. [Metrik dan fungsi fitness](#7-metrik-dan-fungsi-fitness)
8. [Validasi CloudSim](#8-validasi-cloudsim)
9. [Hasil eksperimen](#9-hasil-eksperimen)
10. [Screenshot 100-1000 task](#10-screenshot-100-1000-task)
11. [Batasan dan troubleshooting](#11-batasan-dan-troubleshooting)

## 1. Ringkasan

| Item | Nilai |
|---|---|
| Simulator | CloudSim 7.0.1 (Java 17+, Maven) |
| Algoritma | ABC dan Cuckoo Search (berdiri sendiri, bukan hybrid) |
| Infrastruktur | 1 datacenter, 4 host heterogen, 8 VM |
| Dataset | GoCJ 100, 200, ..., 1000 task |
| Total run | 180 run optimasi, 60 ringkasan, 20 validasi CloudSim |
| Hasil utama | CS menghasilkan makespan rata-rata lebih rendah dan utilisasi lebih tinggi di **semua 30 kombinasi** ukuran x bobot |

## 2. Struktur repository

```text
KEL5-SOKA-CLOUDSIM-METAHEURISTIK/
├── pom.xml                          # dependensi CloudSim 7.0.1
├── run-metaheuristik.ps1            # script menjalankan eksperimen / demo
├── GoCJ Google Cloud Jobs Dataset/  # 10 file dataset + README
├── src/main/java/soka/
│   ├── Main.java                    # alur eksperimen, CSV, laporan, validasi
│   ├── CloudEnv.java                # datacenter, host, VM, simulasi CloudSim
│   ├── Metrics.java                 # makespan, utilisasi, waiting, fitness
│   ├── Demo.java                    # demo singkat 1-20 task
│   └── algo/
│       ├── Scheduler.java           # interface algoritma
│       ├── ABC.java                 # Artificial Bee Colony
│       └── CuckooSearch.java        # Cuckoo Search
├── results/                         # hasil eksekusi lengkap (lihat bagian 9)
└── docs/
    ├── ALUR-EKSPERIMEN.md           # diagram dan langkah alur program
    └── images/                      # screenshot terminal 100-1000 task
```

## 3. Infrastruktur simulasi

| Host | Tipe | PE | MIPS per PE | RAM | Bandwidth | VM di dalamnya |
|---|---|---:|---:|---:|---:|---|
| H0 | A | 1 | 1000 | 2048 MB | 10000 | V0, V1 (500 MIPS, 512 MB) |
| H1 | A | 1 | 1000 | 2048 MB | 10000 | V2, V3 (500 MIPS, 512 MB) |
| H2 | B | 1 | 2000 | 4096 MB | 10000 | V4, V5 (1000 MIPS, 1024 MB) |
| H3 | B | 1 | 2000 | 4096 MB | 10000 | V6, V7 (1000 MIPS, 1024 MB) |

```text
Datacenter DC_0
├── H0: Host A, 1000 MIPS -> V0 500 MIPS + V1 500 MIPS
├── H1: Host A, 1000 MIPS -> V2 500 MIPS + V3 500 MIPS
├── H2: Host B, 2000 MIPS -> V4 1000 MIPS + V5 1000 MIPS
└── H3: Host B, 2000 MIPS -> V6 1000 MIPS + V7 1000 MIPS
```

- Total kapasitas host = total alokasi VM = **6000 MIPS**; tidak ada host yang kelebihan beban.
- `VmSchedulerTimeShared` membagi kapasitas host ke VM.
- `CloudletSchedulerSpaceShared` menjalankan task di setiap VM secara berurutan (antrean FIFO, non-preemptive).
- Placement VM dipaksa: `VM i -> Host i / 2`, sehingga hasilnya selalu sama dengan tabel di atas.
- Task independen dan tersedia sejak awal. Satu task tepat satu VM; satu VM boleh menerima banyak task.

Host dan VM adalah entitas simulasi, bukan mesin fisik. Konfigurasinya ada di [CloudEnv.java](src/main/java/soka/CloudEnv.java). Profil heterogen ini aktif lewat system property `soka.infrastructure.image=true`, yang sudah otomatis dipasang oleh `run-metaheuristik.ps1`.

## 4. Dataset dan parameter eksperimen

Dataset ada di [GoCJ Google Cloud Jobs Dataset/](GoCJ%20Google%20Cloud%20Jobs%20Dataset/). Setiap baris = panjang satu task dalam MI (Million Instructions), rentang 15.000-900.000 MI. Detail per file ada di README folder tersebut.

| Parameter | Nilai |
|---|---|
| Ukuran dataset | 100, 200, 300, 400, 500, 600, 700, 800, 900, 1000 |
| Populasi / iterasi | 30 / 100 (kedua algoritma) |
| ABC | limit scout = 20 |
| CS | pa = 0,25; Levy beta = 1,5; sigma_u = 0,6966 (Mantegna) |
| Bobot makespan / utilisasi (w1/w2) | 0,5/0,5 - 0,7/0,3 - 0,3/0,7 |
| Pengulangan | 3 run per kombinasi, seed 1000, 1001, 1002 |
| Jumlah run | 10 ukuran x 2 algoritma x 3 bobot x 3 run = **180** |
| Ringkasan | 60 baris (rata-rata dan std sampel 3 run) |
| Validasi CloudSim | 20 (bobot 0,5/0,5, run ke-3, tiap ukuran dan algoritma) |

Karena seed tetap, menjalankan ulang program menghasilkan angka yang sama persis.

Alur lengkap program dijelaskan di [docs/ALUR-EKSPERIMEN.md](docs/ALUR-EKSPERIMEN.md).

## 5. Cara menjalankan

### 5.1. Prasyarat

- **JDK 17 atau lebih baru** (diuji dengan JDK 21)
- **Maven 3.9+** di PATH
- Koneksi internet saat pertama kali build untuk mengunduh CloudSim 7.0.1 dari Maven Central

Cek:

```powershell
java -version
mvn -version
```

> Jika repository ini berada di dalam folder `soka-taskscheduling1` yang punya folder `.tools` (JDK 21 + Maven 3.9.9 + repo Maven lokal), script otomatis memakai tool tersebut tanpa instalasi.

### 5.2. Eksperimen lengkap 100-1000 task

```powershell
cd "C:\path\ke\KEL5-SOKA-CLOUDSIM-METAHEURISTIK"
.\run-metaheuristik.ps1
```

Hasil ditulis ke folder `results/`. Untuk menyimpan log terminal sekaligus:

```powershell
.\run-metaheuristik.ps1 *>&1 | Tee-Object -FilePath results\simulation-output.txt
```

Jika PowerShell menolak menjalankan script (`running scripts is disabled`), jalankan sekali:

```powershell
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
```

### 5.3. Opsi lain

```powershell
# Rentang sebagian, ke folder lain agar results/ tidak tertimpa
.\run-metaheuristik.ps1 -StartTasks 100 -EndTasks 300 -OutputDirectory results-uji

# Demo singkat 10 task pertama (tidak menulis CSV)
.\run-metaheuristik.ps1 -Demo 10
```

Tanpa PowerShell (Linux/macOS), perintah Maven setara:

```bash
mvn -q compile exec:java -Dsoka.infrastructure.image=true \
    -Dexec.mainClass=soka.Main "-Dexec.args=--range 100 1000 results"
```

## 6. Algoritma

### 6.1. Representasi solusi

Solusi berupa array indeks VM, satu elemen per task. Contoh `mapping = [0, 4, 1]` artinya T1 -> V0 (H0), T2 -> V4 (H2), T3 -> V1 (H0). Indeks valid 0-7. Urutan task di dalam satu VM mengikuti urutan dataset.

Kedua algoritma mengimplementasikan interface [Scheduler.java](src/main/java/soka/algo/Scheduler.java):

```java
int[] schedule(double[] mi, double[] vmMips, Random rnd);
```

### 6.2. Artificial Bee Colony (ABC)

Implementasi: [ABC.java](src/main/java/soka/algo/ABC.java)

1. **Inisialisasi:** bangkitkan 30 *food source* (mapping acak) dan hitung fitness.
2. **Employed bees:** untuk setiap food source `i`, pilih pembanding acak `k != i`. Ubah `max(1, n/10)` posisi task:
   `v = round(x[i][j] + phi * (x[i][j] - x[k][j]))`, `phi` acak di [-1, 1]. Jika `v` sama dengan nilai lama, pilih VM acak. `floorMod` menjaga indeks tetap 0-7. Kandidat diterima jika fitness lebih kecil (greedy); jika tidak, `trial[i]` bertambah.
3. **Onlooker bees:** 30 kali pilih food source dengan roulette wheel berbobot `fitnessTerburuk - fitness[i] + 1e-9` (fitness kecil = peluang besar), lalu lakukan perbaikan seperti langkah 2.
4. **Scout bees:** food source dengan `trial > 20` diganti mapping acak baru.
5. **Simpan solusi terbaik** di akhir tiap iterasi. Setelah 100 iterasi, kembalikan mapping terbaik.

### 6.3. Cuckoo Search (CS)

Implementasi: [CuckooSearch.java](src/main/java/soka/algo/CuckooSearch.java)

1. **Inisialisasi:** bangkitkan 30 sarang (mapping acak) dan hitung fitness.
2. **Levy flight:** untuk setiap sarang, buat telur baru dengan mengubah `max(1, n/10)` posisi task:
   `delta = round(levy() * 8)`, `levy() = u / |v|^(1/beta)`, `u ~ N(0, 0.6966^2)`, `v ~ N(0, 1)`. Jika `delta = 0`, dipakai +1 atau -1. Telur dibandingkan dengan sarang acak `k` dan menggantikannya jika lebih baik.
3. **Abandon sarang terburuk:** sebanyak `round(0,25 x 30) = 8` kali, sarang dengan fitness terburuk dibangun ulang. Tiap posisi diubah dengan peluang 0,25 memakai selisih dua sarang acak `p` dan `q`.
4. **Simpan solusi terbaik** di akhir tiap iterasi. Setelah 100 iterasi, kembalikan mapping terbaik.

Catatan: posisi task yang diubah dipilih dengan pengembalian (satu task bisa terpilih dua kali). Populasi dan iterasi sama, tetapi jumlah evaluasi fitness ABC dan CS per iterasi tidak sama persis.

## 7. Metrik dan fungsi fitness

Implementasi: [Metrics.java](src/main/java/soka/Metrics.java)

```text
durasi[i]   = MI[i] / MIPS[mapping[i]]
beban[j]    = jumlah durasi semua task di VM j
makespan    = max(beban[j])
utilisasi   = sum(beban[j]) / (makespan x jumlahVM) x 100%
waiting[i]  = jumlah durasi task sebelum task i di VM yang sama
avgWaiting  = rata-rata waiting[i]
lowerBound  = total MI / total MIPS VM
fitness     = w1 x (makespan / lowerBound) - w2 x (utilisasi / 100)
```

- Fitness **diminimalkan** dan bisa bernilai negatif.
- Makespan dinormalisasi dengan `lowerBound` (makespan ideal jika beban terbagi sempurna) agar skalanya sebanding dengan utilisasi.
- Waiting time hanya dilaporkan, tidak masuk ke fitness.
- Semua waktu dalam **detik simulasi**, bukan durasi eksekusi program di laptop. Utilisasi adalah rasio waktu sibuk VM, bukan pengukuran CPU nyata.

## 8. Validasi CloudSim

Optimasi dihitung secara analitis (cepat). Agar yakin hasilnya sesuai simulator, mapping bobot 0,5/0,5 run ke-3 untuk setiap ukuran dan algoritma dijalankan di CloudSim dan wajib lolos tiga pemeriksaan:

1. Kedelapan VM berhasil dibuat **di host yang ditentukan**. Placement aktual disimpan di [topology-observed.csv](results/topology-observed.csv).
2. **Semua task selesai** (jumlah cloudlet selesai = ukuran dataset).
3. **Makespan CloudSim = makespan analitis** dengan toleransi 0,01 detik.

Jika satu pemeriksaan gagal, program berhenti dengan exception. Eksekusi lengkap berakhir dengan:

```text
SELESAI: 180 run | 60 ringkasan | 20 validasi CloudSim LULUS
```

## 9. Hasil eksperimen

### 9.1. File hasil

Semua file di [results/](results/) berasal dari **satu eksekusi lengkap** `.\run-metaheuristik.ps1`.

| File | Isi |
|---|---|
| [results.csv](results/results.csv) | 180 baris: metrik setiap run (`tasks,algo,w1,w2,run,makespan,util,waiting,fitness`) |
| [summary.csv](results/summary.csv) | 60 baris: rata-rata dan std sampel (n-1) dari 3 run |
| [task-assignments.csv](results/task-assignments.csv) | 99.000 baris: penempatan setiap task (host, VM, posisi antrean, mulai, durasi, selesai) |
| [task-distribution/](results/task-distribution/) | 20 file: daftar ID task lengkap per VM (bobot 0,5/0,5, run 3) |
| [topology-observed.csv](results/topology-observed.csv) | Bukti placement 8 VM dari CloudSim |
| [simulation-output.txt](results/simulation-output.txt) | Log terminal lengkap |

### 9.2. Perbandingan bobot 0,5/0,5

Rata-rata ± standar deviasi sampel dari 3 run. Makespan dan waiting dalam detik simulasi. **Tebal** = lebih baik.

| Task | ABC makespan (s) | CS makespan (s) | ABC utilisasi (%) | CS utilisasi (%) | ABC waiting (s) | CS waiting (s) |
|---:|---:|---:|---:|---:|---:|---:|
| 100 | 2390,500 ± 13,892 | **2321,500 ± 9,579** | 93,165 ± 0,355 | **96,341 ± 0,713** | **976,813 ± 8,898** | 995,552 ± 12,558 |
| 200 | 4772,833 ± 18,373 | **4689,000 ± 22,153** | 95,155 ± 0,284 | **96,119 ± 0,866** | 2343,792 ± 12,962 | **2336,077 ± 64,880** |
| 300 | 7399,833 ± 186,117 | **7143,500 ± 39,395** | 94,409 ± 1,960 | **96,743 ± 0,789** | **3420,698 ± 39,069** | 3491,871 ± 21,823 |
| 400 | 9129,000 ± 285,930 | **9003,833 ± 108,307** | 95,633 ± 2,230 | **96,197 ± 1,224** | **4170,997 ± 78,588** | 4180,396 ± 20,379 |
| 500 | 11809,667 ± 135,799 | **11270,333 ± 122,001** | 93,295 ± 1,047 | **96,362 ± 1,055** | 5416,409 ± 66,409 | **5351,478 ± 41,832** |
| 600 | 14998,167 ± 53,020 | **14274,000 ± 58,198** | 92,978 ± 0,275 | **96,177 ± 0,402** | 6732,662 ± 34,858 | **6647,032 ± 67,866** |
| 700 | 16128,667 ± 403,992 | **15170,000 ± 76,099** | 92,123 ± 1,860 | **95,899 ± 0,887** | 7660,482 ± 98,443 | **7501,364 ± 45,583** |
| 800 | 18058,167 ± 375,437 | **17383,500 ± 362,649** | 92,621 ± 1,643 | **95,380 ± 1,015** | 8690,163 ± 71,287 | **8534,429 ± 104,485** |
| 900 | 22811,833 ± 558,428 | **20900,833 ± 248,088** | 90,163 ± 1,209 | **95,844 ± 1,019** | 9747,202 ± 171,149 | **9555,233 ± 37,083** |
| 1000 | 25058,667 ± 449,063 | **22655,667 ± 222,300** | 89,139 ± 1,317 | **95,785 ± 0,707** | 10773,989 ± 72,550 | **10515,057 ± 79,704** |

Hasil untuk bobot 0,7/0,3 dan 0,3/0,7 ada di [summary.csv](results/summary.csv).

### 9.3. Analisis

- **Makespan dan utilisasi:** CS lebih baik di **30 dari 30** kombinasi (10 ukuran x 3 bobot). Selisih makin besar pada ukuran besar: pada 1000 task makespan CS sekitar 9,6% lebih rendah dari ABC (22.655,7 vs 25.058,7 s).
- **Stabilitas:** standar deviasi makespan CS umumnya lebih kecil, artinya hasil CS lebih konsisten antar seed.
- **Waiting time:** tidak dioptimasi langsung. CS lebih rendah di 24 kombinasi, ABC lebih rendah di 6 kombinasi (5 di antaranya pada 100-400 task).
- **Dugaan penyebab:** langkah Levy flight CS sesekali melompat jauh sehingga eksplorasi lebih luas, ditambah pembaruan sarang terburuk tiap iterasi. ABC dengan 1000 task cenderung terjebak karena perubahan 10% posisi acak jarang menurunkan beban VM yang paling sibuk.
- Utilisasi CS di atas 95% di semua ukuran, mendekati pembagian beban ideal pada 6000 MIPS total.

Dengan hanya 3 run per kombinasi, hasil ini belum membuktikan signifikansi statistik dan tidak menjamin optimum global. Eksperimen juga tidak mengukur waktu komputasi optimizer.

## 10. Screenshot 100-1000 task

Setiap screenshot menampilkan, berurutan: tabel pembagian task ABC + validasi CloudSim, tabel pembagian task CS + validasi CloudSim, lalu perbandingan metrik ketiga bobot. Tabel pembagian memakai **bobot 0,5/0,5, run ke-3 (seed 1002)**, sehingga makespan di keterangan gambar adalah nilai run ke-3, bukan rata-rata pada bagian 9.2.

Kolom tabel pembagian: **Host / VM** (penerima task), **MIPS** (kapasitas VM), **Task** (jumlah task di antrean), **Beban (s)** (total durasi task di VM), **Contoh ID task** (maksimal 6 ID pertama). Total kolom Task selalu sama dengan ukuran dataset.

| Task | Screenshot | Makespan run 3 ABC | Makespan run 3 CS | Daftar ID lengkap |
|---:|---|---:|---:|---|
| 100 | [Gambar 1](#gambar-1-100-task) | 2399,500 s | 2326,000 s | [ABC](results/task-distribution/100-ABC-balanced-run3.txt) · [CS](results/task-distribution/100-CS-balanced-run3.txt) |
| 200 | [Gambar 2](#gambar-2-200-task) | 4763,500 s | 4703,500 s | [ABC](results/task-distribution/200-ABC-balanced-run3.txt) · [CS](results/task-distribution/200-CS-balanced-run3.txt) |
| 300 | [Gambar 3](#gambar-3-300-task) | 7186,500 s | 7099,500 s | [ABC](results/task-distribution/300-ABC-balanced-run3.txt) · [CS](results/task-distribution/300-CS-balanced-run3.txt) |
| 400 | [Gambar 4](#gambar-4-400-task) | 8955,000 s | 8881,500 s | [ABC](results/task-distribution/400-ABC-balanced-run3.txt) · [CS](results/task-distribution/400-CS-balanced-run3.txt) |
| 500 | [Gambar 5](#gambar-5-500-task) | 11855,000 s | 11131,000 s | [ABC](results/task-distribution/500-ABC-balanced-run3.txt) · [CS](results/task-distribution/500-CS-balanced-run3.txt) |
| 600 | [Gambar 6](#gambar-6-600-task) | 14948,500 s | 14236,000 s | [ABC](results/task-distribution/600-ABC-balanced-run3.txt) · [CS](results/task-distribution/600-CS-balanced-run3.txt) |
| 700 | [Gambar 7](#gambar-7-700-task) | 16558,000 s | 15251,000 s | [ABC](results/task-distribution/700-ABC-balanced-run3.txt) · [CS](results/task-distribution/700-CS-balanced-run3.txt) |
| 800 | [Gambar 8](#gambar-8-800-task) | 17969,500 s | 17395,500 s | [ABC](results/task-distribution/800-ABC-balanced-run3.txt) · [CS](results/task-distribution/800-CS-balanced-run3.txt) |
| 900 | [Gambar 9](#gambar-9-900-task) | 22398,000 s | 20679,500 s | [ABC](results/task-distribution/900-ABC-balanced-run3.txt) · [CS](results/task-distribution/900-CS-balanced-run3.txt) |
| 1000 | [Gambar 10](#gambar-10-1000-task) | 25050,000 s | 22781,000 s | [ABC](results/task-distribution/1000-ABC-balanced-run3.txt) · [CS](results/task-distribution/1000-CS-balanced-run3.txt) |

#### Gambar 1. 100 task

![Pembagian dan validasi ABC dan CS untuk 100 task](docs/images/host-heterogen-100-task.jpeg)

**Gambar 1.** Pembagian 100 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **100/100 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 2399.500 s** dan **CS 2326.000 s**.

Daftar ID lengkap: [ABC 100 task](results/task-distribution/100-ABC-balanced-run3.txt) dan [CS 100 task](results/task-distribution/100-CS-balanced-run3.txt).

#### Gambar 2. 200 task

![Pembagian dan validasi ABC dan CS untuk 200 task](docs/images/host-heterogen-200-task.jpeg)

**Gambar 2.** Pembagian 200 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **200/200 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 4763.500 s** dan **CS 4703.500 s**.

Daftar ID lengkap: [ABC 200 task](results/task-distribution/200-ABC-balanced-run3.txt) dan [CS 200 task](results/task-distribution/200-CS-balanced-run3.txt).

#### Gambar 3. 300 task

![Pembagian dan validasi ABC dan CS untuk 300 task](docs/images/host-heterogen-300-task.jpeg)

**Gambar 3.** Pembagian 300 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **300/300 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 7186.500 s** dan **CS 7099.500 s**.

Daftar ID lengkap: [ABC 300 task](results/task-distribution/300-ABC-balanced-run3.txt) dan [CS 300 task](results/task-distribution/300-CS-balanced-run3.txt).

#### Gambar 4. 400 task

![Pembagian dan validasi ABC dan CS untuk 400 task](docs/images/host-heterogen-400-task.jpeg)

**Gambar 4.** Pembagian 400 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **400/400 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 8955.000 s** dan **CS 8881.500 s**.

Daftar ID lengkap: [ABC 400 task](results/task-distribution/400-ABC-balanced-run3.txt) dan [CS 400 task](results/task-distribution/400-CS-balanced-run3.txt).

#### Gambar 5. 500 task

![Pembagian dan validasi ABC dan CS untuk 500 task](docs/images/host-heterogen-500-task.jpeg)

**Gambar 5.** Pembagian 500 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **500/500 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 11855.000 s** dan **CS 11131.000 s**.

Daftar ID lengkap: [ABC 500 task](results/task-distribution/500-ABC-balanced-run3.txt) dan [CS 500 task](results/task-distribution/500-CS-balanced-run3.txt).

#### Gambar 6. 600 task

![Pembagian dan validasi ABC dan CS untuk 600 task](docs/images/host-heterogen-600-task.jpeg)

**Gambar 6.** Pembagian 600 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **600/600 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 14948.500 s** dan **CS 14236.000 s**.

Daftar ID lengkap: [ABC 600 task](results/task-distribution/600-ABC-balanced-run3.txt) dan [CS 600 task](results/task-distribution/600-CS-balanced-run3.txt).

#### Gambar 7. 700 task

![Pembagian dan validasi ABC dan CS untuk 700 task](docs/images/host-heterogen-700-task.jpeg)

**Gambar 7.** Pembagian 700 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **700/700 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 16558.000 s** dan **CS 15251.000 s**.

Daftar ID lengkap: [ABC 700 task](results/task-distribution/700-ABC-balanced-run3.txt) dan [CS 700 task](results/task-distribution/700-CS-balanced-run3.txt).

#### Gambar 8. 800 task

![Pembagian dan validasi ABC dan CS untuk 800 task](docs/images/host-heterogen-800-task.jpeg)

**Gambar 8.** Pembagian 800 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **800/800 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 17969.500 s** dan **CS 17395.500 s**.

Daftar ID lengkap: [ABC 800 task](results/task-distribution/800-ABC-balanced-run3.txt) dan [CS 800 task](results/task-distribution/800-CS-balanced-run3.txt).

#### Gambar 9. 900 task

![Pembagian dan validasi ABC dan CS untuk 900 task](docs/images/host-heterogen-900-task.jpeg)

**Gambar 9.** Pembagian 900 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **900/900 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 22398.000 s** dan **CS 20679.500 s**.

Daftar ID lengkap: [ABC 900 task](results/task-distribution/900-ABC-balanced-run3.txt) dan [CS 900 task](results/task-distribution/900-CS-balanced-run3.txt).

#### Gambar 10. 1000 task

![Pembagian dan validasi ABC dan CS untuk 1000 task](docs/images/host-heterogen-1000-task.jpeg)

**Gambar 10.** Pembagian 1000 task ke 4 host dan 8 VM. ABC dan CS masing-masing menyelesaikan **1000/1000 task** dan lolos validasi CloudSim. Makespan run ketiga: **ABC 25050.000 s** dan **CS 22781.000 s**.

Daftar ID lengkap: [ABC 1000 task](results/task-distribution/1000-ABC-balanced-run3.txt) dan [CS 1000 task](results/task-distribution/1000-CS-balanced-run3.txt).

## 11. Batasan dan troubleshooting

### Batasan

- Task independen, tanpa dependensi, deadline, atau biaya; semua tersedia di detik 0.
- Hanya CPU (MIPS) yang memengaruhi durasi; RAM, bandwidth, dan ukuran file cloudlet tidak memengaruhi waktu.
- Satu datacenter, tanpa latensi jaringan dan tanpa kegagalan host.
- 3 run per kombinasi; untuk klaim statistik diperlukan lebih banyak run dan uji signifikansi.

### Troubleshooting

| Masalah | Solusi |
|---|---|
| `Maven tidak ditemukan` | Instal Maven 3.9+ dan pastikan `mvn -version` berjalan |
| `Could not resolve dependencies ... cloudsim:7.0.1` | Pastikan ada koneksi internet saat build pertama |
| `running scripts is disabled` | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` |
| `NoSuchFileException: GoCJ Google Cloud Jobs Dataset/...` | Jalankan dari folder repository; jangan ubah nama folder dataset |
| MIPS di terminal 500/1000 per host (bukan 1000/2000) | Jalankan lewat `run-metaheuristik.ps1` atau tambahkan `-Dsoka.infrastructure.image=true` |
| `Validasi CloudSim gagal` | Jangan pakai hasilnya; periksa perubahan kode di `CloudEnv.java` / `Metrics.java` |
