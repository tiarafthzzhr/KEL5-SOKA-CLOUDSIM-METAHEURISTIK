# Alur Eksperimen

Dokumen ini menjelaskan urutan kerja program [Main.java](../src/main/java/soka/Main.java) dari awal sampai file hasil tersimpan.

## Diagram alur

```mermaid
flowchart TD
    A([Mulai]) --> B["Bangun profil infrastruktur<br/>1 DC, 2 Host A + 2 Host B, 8 VM"]
    B --> C["Baca GoCJ_Dataset_N.txt<br/>N = 100, 200, ..., 1000"]
    C --> D["Untuk setiap bobot w1/w2:<br/>0.5/0.5, 0.7/0.3, 0.3/0.7"]
    D --> E["ABC: 3 run (seed 1000-1002)<br/>populasi 30, iterasi 100, limit 20"]
    D --> F["Cuckoo Search: 3 run (seed 1000-1002)<br/>populasi 30, iterasi 100, pa 0.25"]
    E --> G["Hitung makespan, utilisasi,<br/>waiting time, fitness tiap run"]
    F --> G
    G --> H["Tulis results.csv, summary.csv,<br/>task-assignments.csv"]
    H --> I{"Bobot 0.5/0.5?"}
    I -- ya --> J["Mapping run ke-3 dijalankan di CloudSim<br/>cek placement 8 VM + makespan"]
    J --> K["Cetak tabel pembagian task per host/VM<br/>dan simpan task-distribution/"]
    I -- tidak --> L
    K --> L["Cetak perbandingan rata-rata ± std"]
    L --> M{"N < 1000?"}
    M -- ya --> C
    M -- tidak --> N([Selesai: 180 run, 60 ringkasan, 20 validasi])
    classDef setup fill:#e0f2fe,color:#0c4a6e,stroke:#0284c7;
    classDef search fill:#dcfce7,color:#14532d,stroke:#16a34a;
    classDef verify fill:#fef3c7,color:#78350f,stroke:#d97706;
    classDef result fill:#ede9fe,color:#4c1d95,stroke:#7c3aed;
    class B,C setup;
    class D,E,F,G search;
    class I,J,K verify;
    class H,L,M,N result;
```

## Langkah demi langkah

1. **Validasi topologi.** `CloudEnv.validateTopology()` memastikan 1 datacenter, minimal 2 host, minimal 2 VM per host, dan jumlah VM = host x VM per host.
2. **Baca dataset.** Untuk setiap ukuran N, seluruh baris `GoCJ_Dataset_N.txt` dibaca menjadi array MI.
3. **Optimasi.** Untuk setiap kombinasi bobot, ABC lalu CS masing-masing dijalankan 3 kali dengan `new Random(1000 + run)`. Seed tetap membuat hasil dapat diulang persis.
4. **Cek mapping.** Panjang mapping harus N dan setiap indeks VM harus 0-7.
5. **Hitung metrik** dengan [Metrics.java](../src/main/java/soka/Metrics.java) dan tulis satu baris per run ke `results.csv`, serta seluruh penempatan task ke `task-assignments.csv`.
6. **Ringkas.** Rata-rata dan standar deviasi sampel (penyebut n-1) dari 3 run ditulis ke `summary.csv`.
7. **Validasi CloudSim.** Hanya untuk bobot 0.5/0.5 run ke-3, mapping dikirim ke CloudSim 7.0.1:
   - setiap VM wajib dibuat di host yang ditentukan (`V0,V1 -> H0`, `V2,V3 -> H1`, `V4,V5 -> H2`, `V6,V7 -> H3`);
   - semua cloudlet wajib selesai;
   - selisih makespan CloudSim terhadap makespan analitis maksimal 0,01 detik.
   Jika salah satu gagal, program berhenti dan hasil tidak boleh dipakai.
8. **Laporan.** Tabel pembagian task per host/VM dicetak di terminal dan daftar ID lengkap disimpan di `task-distribution/`.

## Jumlah keluaran

| Hitungan | Rumus | Nilai |
|---|---|---:|
| Run optimasi | 10 ukuran x 2 algoritma x 3 bobot x 3 run | 180 |
| Baris ringkasan | 10 ukuran x 2 algoritma x 3 bobot | 60 |
| Validasi CloudSim | 10 ukuran x 2 algoritma (bobot 0.5/0.5, run 3) | 20 |
| Baris penempatan task | (100 + 200 + ... + 1000) x 2 algoritma x 3 bobot x 3 run | 99.000 |
