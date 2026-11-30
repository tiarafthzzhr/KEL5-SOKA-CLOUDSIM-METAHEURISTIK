# Dataset GoCJ (Google Cloud Jobs)

Setiap file berisi satu panjang task per baris, dalam **MI (Million Instructions)**. Baris pertama menjadi task T1; baris kosong diabaikan. Semua task dianggap tersedia sejak awal simulasi.

| File | Jumlah task | MI minimum | MI maksimum | Total MI |
|---|---:|---:|---:|---:|
| [GoCJ_Dataset_100.txt](GoCJ_Dataset_100.txt) | 100 | 15.000 | 900.000 | 13.509.500 |
| [GoCJ_Dataset_200.txt](GoCJ_Dataset_200.txt) | 200 | 15.000 | 900.000 | 27.219.500 |
| [GoCJ_Dataset_300.txt](GoCJ_Dataset_300.txt) | 300 | 15.000 | 900.000 | 41.526.000 |
| [GoCJ_Dataset_400.txt](GoCJ_Dataset_400.txt) | 400 | 15.000 | 900.000 | 51.869.500 |
| [GoCJ_Dataset_500.txt](GoCJ_Dataset_500.txt) | 500 | 15.000 | 900.000 | 65.001.500 |
| [GoCJ_Dataset_600.txt](GoCJ_Dataset_600.txt) | 600 | 15.000 | 900.000 | 82.341.000 |
| [GoCJ_Dataset_700.txt](GoCJ_Dataset_700.txt) | 700 | 15.000 | 900.000 | 87.493.500 |
| [GoCJ_Dataset_800.txt](GoCJ_Dataset_800.txt) | 800 | 15.000 | 900.000 | 98.958.000 |
| [GoCJ_Dataset_900.txt](GoCJ_Dataset_900.txt) | 900 | 15.000 | 900.000 | 120.047.000 |
| [GoCJ_Dataset_1000.txt](GoCJ_Dataset_1000.txt) | 1000 | 15.000 | 900.000 | 129.662.000 |

Program membaca file sesuai ukuran: eksperimen 300 task membaca seluruh `GoCJ_Dataset_300.txt`, bukan mengambil 300 baris pertama dari file lain. Jumlah baris berisi angka wajib sama dengan ukuran file; jika tidak, program berhenti dengan pesan error.

Dataset hanya memasok beban kerja. Datacenter, host, dan VM didefinisikan di [CloudEnv.java](../src/main/java/soka/CloudEnv.java). Nilai dan urutan baris disalin apa adanya dari kumpulan GoCJ yang dipakai pada tugas sebelumnya.
