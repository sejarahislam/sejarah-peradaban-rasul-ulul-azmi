-- ==============================================================================
-- SCHEMA DATABASE SUPABASE: PETUALANGAN 5 RASUL ULUL AZMI
-- Jalankan SQL ini di SQL Editor pada Dashboard Supabase Anda
-- ==============================================================================

-- 1. Tabel Pengaturan Web & Identitas Akademik (Kelompok, Dosen, Logo, Teks Hero)
CREATE TABLE IF NOT EXISTS public.site_settings (
    id INT PRIMARY KEY DEFAULT 1,
    site_badge TEXT DEFAULT '✦ SEJARAH ISLAM INTERAKTIF ✦',
    hero_title TEXT DEFAULT 'Petualangan 5 Rasul Ulul Azmi',
    hero_subtitle TEXT DEFAULT 'Kenapa mereka disebut paling sabar & paling kuat? Yuk klik satu-satu, ikuti kisahnya dari banjir besar sampai cahaya terakhir di Madinah, dengarkan audionya, dan kumpulkan hadiah misteri!',
    logo_url TEXT DEFAULT '',
    group_name TEXT DEFAULT 'Kelompok 1 - Sejarah Peradaban Islam',
    lecturer_name TEXT DEFAULT 'Dr. H. Ahmad Fauzi, M.Ag.',
    footer_text TEXT DEFAULT 'Dibuat untuk belajar bareng • Sejarah Ulul Azmi • Untuk anak-anak & orang dewasa yang masih penasaran',
    adult_message_kids TEXT DEFAULT 'Berani, Jujur & Sabar.',
    adult_message_adults TEXT DEFAULT 'Membangun peradaban itu butuh puluhan tahun konsistensi, bukan hasil instan semalam.',
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Tabel Anggota Kelompok
CREATE TABLE IF NOT EXISTS public.group_members (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    nim TEXT NOT NULL,
    role TEXT DEFAULT 'Anggota',
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Tabel Materi 5 Rasul Ulul Azmi (Bisa ditambah, diubah, dihapus dari Admin)
CREATE TABLE IF NOT EXISTS public.prophets (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    slug TEXT UNIQUE NOT NULL,
    emoji TEXT NOT NULL DEFAULT '🌙',
    tag TEXT NOT NULL,
    name TEXT NOT NULL,
    badge_text TEXT NOT NULL,
    short_desc TEXT NOT NULL,
    sub_title TEXT NOT NULL,
    theme_color TEXT NOT NULL DEFAULT '#4D96FF',
    timeline JSONB NOT NULL DEFAULT '[]'::jsonb,
    story_kids TEXT NOT NULL,
    story_full TEXT NOT NULL,
    why_ulul_azmi TEXT NOT NULL,
    civilization TEXT NOT NULL,
    quote_text TEXT NOT NULL,
    quote_source TEXT NOT NULL,
    adult_lesson TEXT NOT NULL,
    audio_script TEXT NOT NULL,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Tabel Garis Waktu Peradaban (Big Timeline)
CREATE TABLE IF NOT EXISTS public.civilization_timeline (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    era_label TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT NOT NULL,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Tabel Soal Kuis Interaktif
CREATE TABLE IF NOT EXISTS public.quiz_questions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    question TEXT NOT NULL,
    options JSONB NOT NULL DEFAULT '[]'::jsonb,
    correct_index INT NOT NULL DEFAULT 0,
    explanation TEXT DEFAULT '',
    points_reward INT DEFAULT 25,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Tabel Katalog Hadiah Random (Gacha / Peti Harta Karun)
CREATE TABLE IF NOT EXISTS public.rewards_catalog (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    icon TEXT NOT NULL DEFAULT '🎁',
    name TEXT NOT NULL,
    rarity TEXT NOT NULL DEFAULT 'Common', -- Common, Rare, Epic, Legendary
    description TEXT NOT NULL,
    bonus_points INT DEFAULT 10,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Tabel Progres Pemain (Level, Point, Hadiah yang didapat - opsional sync cloud)
CREATE TABLE IF NOT EXISTS public.player_progress (
    player_id TEXT PRIMARY KEY,
    player_name TEXT DEFAULT 'Petualang Cilik',
    points INT DEFAULT 0,
    level INT DEFAULT 1,
    completed_prophets JSONB DEFAULT '[]'::jsonb,
    unlocked_rewards JSONB DEFAULT '[]'::jsonb,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ==============================================================================
-- ROW LEVEL SECURITY (RLS) - AMAN & BISA DIAKSES PUBLIK UNTUK BACA, ADMIN UNTUK EDIT
-- ==============================================================================
ALTER TABLE public.site_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.group_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.prophets ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.civilization_timeline ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.rewards_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.player_progress ENABLE ROW LEVEL SECURITY;

-- Hapus policy lama jika ada agar tidak error 42710
DO $$ 
BEGIN
    DROP POLICY IF EXISTS "Public Read site_settings" ON public.site_settings;
    DROP POLICY IF EXISTS "Admin All site_settings" ON public.site_settings;
    DROP POLICY IF EXISTS "Public Read group_members" ON public.group_members;
    DROP POLICY IF EXISTS "Admin All group_members" ON public.group_members;
    DROP POLICY IF EXISTS "Public Read prophets" ON public.prophets;
    DROP POLICY IF EXISTS "Admin All prophets" ON public.prophets;
    DROP POLICY IF EXISTS "Public Read civilization_timeline" ON public.civilization_timeline;
    DROP POLICY IF EXISTS "Admin All civilization_timeline" ON public.civilization_timeline;
    DROP POLICY IF EXISTS "Public Read quiz_questions" ON public.quiz_questions;
    DROP POLICY IF EXISTS "Admin All quiz_questions" ON public.quiz_questions;
    DROP POLICY IF EXISTS "Public Read rewards_catalog" ON public.rewards_catalog;
    DROP POLICY IF EXISTS "Admin All rewards_catalog" ON public.rewards_catalog;
    DROP POLICY IF EXISTS "Public All player_progress" ON public.player_progress;
END $$;

-- Policy Baca Publik (Semua Pengunjung Web)
CREATE POLICY "Public Read site_settings" ON public.site_settings FOR SELECT USING (true);
CREATE POLICY "Public Read group_members" ON public.group_members FOR SELECT USING (true);
CREATE POLICY "Public Read prophets" ON public.prophets FOR SELECT USING (true);
CREATE POLICY "Public Read civilization_timeline" ON public.civilization_timeline FOR SELECT USING (true);
CREATE POLICY "Public Read quiz_questions" ON public.quiz_questions FOR SELECT USING (true);
CREATE POLICY "Public Read rewards_catalog" ON public.rewards_catalog FOR SELECT USING (true);
CREATE POLICY "Public All player_progress" ON public.player_progress FOR ALL USING (true) WITH CHECK (true);

-- Policy Tulis/Ubah/Hapus Khusus Admin Login (Authenticated / UID Owner: c7b674f1-397c-49cf-9254-149ba02105fd)
CREATE POLICY "Admin All site_settings" ON public.site_settings FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Admin All group_members" ON public.group_members FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Admin All prophets" ON public.prophets FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Admin All civilization_timeline" ON public.civilization_timeline FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Admin All quiz_questions" ON public.quiz_questions FOR ALL TO authenticated USING (true) WITH CHECK (true);
CREATE POLICY "Admin All rewards_catalog" ON public.rewards_catalog FOR ALL TO authenticated USING (true) WITH CHECK (true);

-- ==============================================================================
-- DATA AWAL (SEED DATA) LENGKAP & MUDAH DIPAHAMI SEMUA UMUR
-- ==============================================================================
INSERT INTO public.site_settings (id, site_badge, hero_title, hero_subtitle, logo_url, group_name, lecturer_name, footer_text, adult_message_kids, adult_message_adults)
VALUES (
    1,
    '✦ SEJARAH ISLAM INTERAKTIF ✦',
    'Petualangan 5 Rasul Ulul Azmi',
    'Kenapa mereka disebut paling sabar & paling kuat? Yuk klik satu-satu, dengarkan cerita audionya, selesaikan kuis, naikkan levelmu, dan buka peti hadiah misteri!',
    '',
    'Kelompok 1 • Sejarah Peradaban Islam',
    'Dr. H. Ahmad Fauzi, M.Ag.',
    'Dibuat untuk belajar bareng • Sejarah Ulul Azmi • Ramah untuk anak-anak hingga orang dewasa',
    'Berani membela kebenaran, jujur, dan sabar dalam setiap ujian.',
    'Membangun peradaban manusia butuh ketekunan lintas generasi, visi jangka panjang, dan kasih sayang tanpa batas.'
) ON CONFLICT (id) DO NOTHING;

INSERT INTO public.group_members (name, nim, role, sort_order) VALUES
('Leon D. Roosevelt Delano', '2026101001', 'Ketua Kelompok & Developer', 1),
('Anggota Kedua', '2026101002', 'Penyusun Materi Sejarah', 2),
('Anggota Ketiga', '2026101003', 'Kurator Kuis & Audio', 3);

INSERT INTO public.prophets (slug, emoji, tag, name, badge_text, short_desc, sub_title, theme_color, timeline, story_kids, story_full, why_ulul_azmi, civilization, quote_text, quote_source, adult_lesson, audio_script, sort_order)
VALUES
(
    'nuh', '🚢', 'ULUL AZMI 1 • SEKITAR 3900 - 2900 SM', 'Nabi Nuh AS', 'SANG PEMBANGUN KAPAL',
    '950 tahun berdakwah tanpa menyerah, membangun kapal raksasa, dan selamat dari banjir besar.',
    '950 Tahun Berdakwah dengan Kesabaran Tanpa Batas', '#4D96FF',
    '[{"t":"1. Awal Dakwah","d":"Kaum Bani Rasib menyembah patung berhala (Wadd, Suwa, Yaghuts). Nabi Nuh mengajak mereka kembali menyembah Allah."},{"t":"2. Sabar 950 Tahun","d":"Selama hampir seribu tahun, hanya sekitar 80 orang yang beriman. Nabi Nuh diejek gila namun tetap lembut."},{"t":"3. Perintah Buat Kapal","d":"Allah memerintahkan membuat bahtera kayu raksasa di tengah daratan kering, jauh dari laut."},{"t":"4. Banjir Bandang","d":"Air memancar dari bumi dan turun deras dari langit. Orang beriman dan sepasang hewan naik ke kapal."},{"t":"5. Awal Peradaban Baru","d":"Kapal berlabuh di Bukit Judi. Manusia memulai kehidupan baru yang bersih dari kemusyrikan."}]'::jsonb,
    'Bayangkan kamu menasihati temanmu bukan sehari atau seminggu, tapi 950 tahun! Walaupun diejek saat membuat kapal raksasa di daratan kering, Nabi Nuh tetap taat pada Allah. Ketika hujan turun sangat deras dan air menutupi gunung, hanya Nabi Nuh, orang-orang beriman, dan hewan-hewan di dalam kapal yang selamat.',
    'Nabi Nuh AS diutus kepada kaum yang telah menyimpang jauh dari ajaran Nabi Idris AS dan menyembah patung-patung leluhur mereka. Dalam Al-Qur''an Surah Nuh, dikisahkan betapa gigihnya beliau berdakwah siang dan malam, secara sembunyi-sembunyi maupun terang-terangan. Namun kaumnya menutup telinga dengan jari dan menyelimuti wajah dengan pakaian karena enggan mendengar kebenaran. Setelah hampir satu milenium penuh kesabaran, Allah memerintahkan beliau membangun bahtera tiga tingkat dengan bimbingan wahyu. Saat banjir bah melanda seluruh negeri, bahkan putra kandungnya sendiri (Kan''an) menolak naik kapal dan tenggelam bersama kaum yang ingkar. Setelah air surut di Bukit Judi, umat manusia memulai babak baru peradaban di bawah bimbingan tauhid.',
    'Sabar berdakwah selama 950 tahun penuh cemoohan tanpa pernah berhenti atau putus asa, serta keteguhan hati saat keluarga dekat sendiri menolak beriman.',
    'Pelopor teknologi perkapalan kayu skala besar, konservasi pasangan satwa, tata kelola pertanian pasca-banjir, dan kebangkitan ulang peradaban manusia (Bapak Kedua Manusia).',
    'Ya Tuhanku, ampunilah aku, ibu bapakku, dan siapa pun yang memasuki rumahku dengan beriman dan semua orang yang beriman laki-laki dan perempuan.',
    'QS. Nuh: 28',
    'Perubahan sosial dan peradaban tidak pernah terjadi dalam semalam. Kepemimpinan sejati diuji bukan dari seberapa banyak pengikut yang bertepuk tangan hari ini, melainkan seberapa konsisten kita menjaga nilai kebenaran meski berjalan sendirian.',
    'Kisah Nabi Nuh Alaihissalam, Sang Pembangun Kapal Raksasa. Bayangkan berdakwah selama sembilan ratus lima puluh tahun! Meski diejek saat membangun bahtera raksasa di tengah daratan kering, Nabi Nuh tetap sabar dan taat kepada Allah. Ketika banjir besar datang menenggelamkan negeri, kapal itu menyelamatkan orang-orang beriman dan berbagai pasangan hewan, menjadi awal kebangkitan peradaban manusia yang baru.',
    1
),
(
    'ibrahim', '🔥', 'ULUL AZMI 2 • SEKITAR 2000 - 1800 SM', 'Nabi Ibrahim AS', 'BAPAK PARA NABI',
    'Berani melawan Raja Namrud, dibakar api namun terasa dingin, dan membangun Ka''bah.',
    'Bapak Para Nabi (Abul Anbiya) & Pembangun Ka''bah', '#FF8A3D',
    '[{"t":"1. Pencarian Kebenaran","d":"Ibrahim mengamati bintang, bulan, dan matahari, lalu menyimpulkan Pencipta alam semesta jauh lebih agung."},{"t":"2. Menghancurkan Berhala","d":"Ibrahim menghancurkan berhala kecuali yang paling besar untuk menyadarkan logika kaumnya."},{"t":"3. Mukjizat Api Dingin","d":"Raja Namrud membakar Ibrahim di kobaran api raksasa, namun Allah memerintahkan api menjadi dingin."},{"t":"4. Hijrah ke Lembah Mekkah","d":"Menempatkan Siti Hajar dan bayi Ismail di lembah tandus Mekkah hingga muncul mata air Zamzam."},{"t":"5. Membangun Ka''bah & Kurban","d":"Mendirikan Baitullah bersama Ismail dan lulus ujian penyembelihan yang diganti domba surga."}]'::jsonb,
    'Waktu masih muda, Nabi Ibrahim berani bertanya: kenapa orang-orang menyembah patung yang tidak bisa bicara atau menolong dirinya sendiri? Karena keberaniannya, Raja Namrud menghukumnya dengan membakarnya di api yang sangat besar. Tapi atas izin Allah, api itu berubah menjadi sejuk dan dingin! Nabi Ibrahim juga membangun Ka''bah di Mekkah bersama putranya, Nabi Ismail.',
    'Lahir di tengah masyarakat Babilonia yang dipimpin Raja Namrud yang mengaku sebagai tuhan, Nabi Ibrahim AS menggunakan akal sehat dan dialog kritis untuk meruntuhkan takhayul penyembahan berhala. Setelah selamat dari pembakaran hidup-hidup berkat mukjizat Allah ("Wahai api, jadilah dingin dan penyelamat bagi Ibrahim"), beliau menempuh perjalanan hijrah panjang melintasi Mesopotamia, Syam, Palestina, Mesir, hingga Jazirah Arab. Di lembah Bakkah (Mekkah) yang tandus, tawakal keluarganya melahirkan keajaiban sumur Zamzam. Kelak bersama putranya Nabi Ismail AS, beliau meninggikan fondasi Ka''bah sebagai kiblat umat manusia dan mewariskan syariat haji serta ibadah kurban.',
    'Keberanian intelektual melawan tirani penguasa sendirian, serta kepatuhan mutlak kepada perintah Allah bahkan ketika diuji untuk mengorbankan putra kesayangannya.',
    'Peletak dasar peradaban kota suci Mekkah sebagai pusat pertemuan global, tradisi syariat Haji dan Kurban, serta silsilah keturunan para nabi besar (Bani Israil dan Bangsa Arab).',
    'Wahai api! Jadilah kamu dingin, dan menjadi keselamatan bagi Ibrahim!',
    'QS. Al-Anbiya: 69',
    'Kemajuan peradaban selalu dimulai dari keberanian berpikir kritis dan mempertanyakan tradisi yang keliru. Ibrahim mengajarkan bahwa iman yang kokoh bukanlah ikut-ikutan tanpa ilmu, melainkan keyakinan yang lahir dari pencarian kebenaran dan pengorbanan nyata.',
    'Kisah Nabi Ibrahim Alaihissalam, Bapak Para Nabi. Dengan kecerdasan dan keberaniannya, beliau meruntuhkan berhala kaumnya dan menghadapi Raja Namrud yang zalim. Saat dilempar ke dalam kobaran api raksasa, Allah menjadikan api itu dingin dan menyelamatkannya. Bersama putranya Ismail, beliau membangun Ka''bah yang menjadi kiblat umat Islam hingga hari ini.',
    2
),
(
    'musa', '🌊', 'ULUL AZMI 3 • SEKITAR 1400 - 1200 SM', 'Nabi Musa AS', 'PEMBELAH LAUT MERAH',
    'Tumbuh di istana Firaun, membebaskan Bani Israil dari perbudakan, dan membelah Laut Merah.',
    'Kalimullah, Pembebas Bani Israil & Pembelah Lautan', '#6BCB77',
    '[{"t":"1. Hanyut di Sungai Nil","d":"Ibu Musa menghanyutkan bayinya dalam peti ke Sungai Nil dan justru diasuh oleh istri Firaun, Asiyah."},{"t":"2. Hijrah ke Madyan","d":"Belajar kesabaran dan kepemimpinan sebagai penggembala kambing Nabi Syuaib selama 10 tahun."},{"t":"3. Wahyu di Bukit Tursina","d":"Allah berbicara langsung kepada Musa dan membekalinya mukjizat tongkat serta tangan bercahaya."},{"t":"4. Menghadapi Firaun","d":"Menyeru Firaun membebaskan Bani Israil. Para penyihir istana justru bersujud beriman melihat mukjizat Musa."},{"t":"5. Terbelahnya Laut Merah","d":"Tongkat Musa memukul laut hingga terbelah menjadi 12 jalan kering, menenggelamkan pasukan Firaun."}]'::jsonb,
    'Saat bayi, Nabi Musa dihanyutkan di Sungai Nil agar selamat dari pasukan jahat Firaun, dan ajaibnya malah dibesarkan di dalam istana Firaun sendiri! Ketika dewasa, Allah memberi Nabi Musa tongkat ajaib. Saat dikejar tentara Firaun sampai mentok di pinggir Laut Merah, Nabi Musa memukulkan tongkatnya dan laut pun terbelah menjadi jalan raya yang kering!',
    'Nabi Musa AS adalah nabi yang paling sering disebut namanya dalam Al-Qur''an karena kompleksitas perjuangannya menghadapi dua tantangan sekaligus: tirani eksternal Firaun dan mentalitas budak kaumnya sendiri (Bani Israil). Setelah menerima wahyu langsung di Lembah Suci Thuwa (Bukit Tursina), Musa bersama saudaranya Nabi Harun AS berdiplomasi menghadapi Firaun. Melalui serangkaian tanda kebesaran Allah hingga peristiwa eksodus malam hari, Laut Merah terbelah membentangkan jalan bagi Bani Israil sementara Firaun dan bala tentaranya ditenggelamkan. Di Gunung Sinai, Musa menerima kitab Taurat sebagai pedoman hukum tertulis.',
    'Keberanian luar biasa menghadapi diktator paling berkuasa di muka bumi serta kesabaran ekstra membimbing umat yang keras kepala selama 40 tahun di padang pasir.',
    'Pembebasan manusia dari sistem perbudakan masif, kodifikasi hukum tertulis (Taurat / Ten Commandments), dan pembentukan struktur masyarakat merdeka berbasis hukum.',
    'Sekali-kali tidak akan tersusul; sesungguhnya Tuhanku bersamaku, kelak Dia akan memberi petunjuk kepadaku.',
    'QS. Asy-Syu''ara: 62',
    'Krisis terberat sering kali muncul tepat sebelum kemenangan. Saat berada di titik buntu antara laut di depan dan musuh di belakang, kepanikan hanya menghancurkan harapan. Selain itu, membebaskan fisik manusia dari penjajahan jauh lebih mudah daripada membebaskan mentalitas mereka agar siap hidup mandiri dan taat aturan.',
    'Kisah Nabi Musa Alaihissalam, Sang Pembelah Laut Merah. Dihanyutkan di Sungai Nil saat bayi dan dibesarkan di istana Firaun, Nabi Musa kembali untuk membebaskan kaumnya dari perbudakan. Ketika terjepit di tepi Laut Merah oleh pasukan Firaun, tongkatnya membelah lautan menjadi jalan kering yang menyelamatkan orang-orang beriman.',
    3
),
(
    'isa', '🕊️', 'ULUL AZMI 4 • ABAD KE-1 MASEHI', 'Nabi Isa AS', 'SANG PEMBAWA KASIH',
    'Lahir secara ajaib tanpa ayah, menyembuhkan orang sakit dengan izin Allah, dan mengajarkan kasih sayang.',
    'Al-Masih, Ruhullah & Pembawa Risalah Kasih Sayang', '#9B5DE5',
    '[{"t":"1. Kelahiran Ajaib","d":"Lahir dari wanita suci Siti Maryam tanpa ayah di bawah pohon kurma. Bayi Isa berbicara membela ibunya."},{"t":"2. Mukjizat Penyembuhan","d":"Dengan izin Allah, Isa menyembuhkan kebutaan sejak lahir, penyakit kusta, dan menghidupkan orang mati."},{"t":"3. Dakwah Kitab Injil","d":"Mengajarkan kemurnian tauhid, kasih sayang, kerendahan hati, dan kepedulian kepada kaum miskin."},{"t":"4. Kesetiaan Kaum Hawariyyun","d":"Didampingi murid-murid setia yang menyebarkan ajaran kedamaian di tengah tekanan penguasa Romawi."},{"t":"5. Diangkat ke Sisi Allah","d":"Allah menyelamatkan Isa dari upaya penyaliban dengan mengangkatnya ke langit."}]'::jsonb,
    'Nabi Isa lahir dengan cara yang sangat istimewa dari seorang ibu yang sangat salehah bernama Maryam, tanpa memiliki ayah. Waktu masih bayi di buaian, Nabi Isa sudah bisa berbicara untuk membela ibunya! Ketika dewasa, atas izin Allah, Nabi Isa bisa menyembuhkan orang buta, menyembuhkan penyakit kulit yang parah, dan selalu mengajarkan kasih sayang kepada sesama.',
    'Nabi Isa AS diutus di wilayah Palestina pada masa kekuasaan Kekaisaran Romawi, ketika kehidupan beragama Bani Israil terjebak dalam formalitas kaku, kesombongan, dan hilangnya empati sosial. Melalui kelahiran mukjizat dari Maryam binti Imran, Allah membekali Isa dengan Kitab Injil dan berbagai mukjizat nyata seperti membentuk burung dari tanah liat lalu meniupnya hingga hidup dengan izin Allah, serta menyembuhkan penyakit yang tak tersembuhkan secara medis. Dakwahnya yang menyentuh hati kaum tertindas memicu kedengkian sebagian pemuka agama yang bersekongkol dengan penguasa untuk menangkapnya, namun Allah menyelamatkan beliau dengan mengangkatnya ke langit.',
    'Tetap teguh menyampaikan kebenaran dengan kelembutan, cinta kasih, dan pengampunan meskipun dikhianati, difitnah, dan diburu untuk dibunuh.',
    'Revolusi etika kemanusiaan berbasis kasih sayang, penghormatan terhadap martabat kaum lemah dan fakir miskin, serta landasan moral pelayanan kesehatan bagi orang sakit.',
    'Sesungguhnya aku hamba Allah, Dia memberiku Kitab (Injil) dan Dia menjadikan aku seorang Nabi.',
    'QS. Maryam: 30',
    'Aturan dan hukum tanpa empati akan berubah menjadi alat penindasan yang dingin. Nabi Isa mengingatkan peradaban manusia bahwa inti dari spiritualitas adalah ketulusan hati, kerendahan hati, dan keberpihakan kepada mereka yang terpinggirkan.',
    'Kisah Nabi Isa Alaihissalam, Sang Pembawa Kasih. Lahir secara ajaib dari ibunda Maryam tanpa ayah, bayi Isa langsung berbicara membela kesucian ibunya. Atas izin Allah, beliau menyembuhkan orang buta dan sakit kusta, serta mengajarkan cinta kasih, kerendahan hati, dan kepedulian terhadap sesama.',
    4
),
(
    'muhammad', '🌙', 'ULUL AZMI 5 • 571 - 632 MASEHI', 'Nabi Muhammad SAW', 'PENUTUP PARA NABI',
    'Rahmat bagi seluruh alam, menyatukan peradaban dengan ilmu, akhlak mulia, dan Piagam Madinah.',
    'Khatamul Anbiya & Rahmatan Lil ''Alamin', '#00A896',
    '[{"t":"1. Lahir di Tahun Gajah (571 M)","d":"Tumbuh sebagai anak yatim piatu yang sangat jujur hingga masyarakat Mekkah memberinya gelar Al-Amin."},{"t":"2. Wahyu Pertama di Gua Hira","d":"Menerima perintah pertama Iqra (Bacalah!), menandai dimulainya peradaban ilmu pengetahuan dan Al-Qur''an."},{"t":"3. Ketabahan di Mekkah & Thaif","d":"13 tahun diboikot, dihina, dan dilempari batu di Thaif, namun beliau justru mendoakan kebaikan bagi mereka."},{"t":"4. Hijrah & Piagam Madinah","d":"Membangun masyarakat majemuk yang damai dengan konstitusi tertulis pertama yang menjamin hak semua warga."},{"t":"5. Fathu Mekkah (630 M)","d":"Membebaskan Mekkah tanpa pertumpahan darah dan memaafkan seluruh musuh yang dahulu menyakitinya."}]'::jsonb,
    'Sejak kecil, Nabi Muhammad sudah menjadi anak yatim piatu, tetapi beliau tumbuh menjadi anak yang paling jujur dan suka menolong sehingga dijuluki Al-Amin (yang dapat dipercaya). Walaupun pernah dilempari batu dan diusir dari kampung halamannya, Nabi Muhammad tidak pernah membalas dendam. Saat kembali ke Mekkah sebagai pemenang, beliau justru memaafkan semuanya!',
    'Nabi Muhammad SAW adalah penutup seluruh rangkaian kenabian (Khatamul Anbiya) yang membawa risalah Al-Qur''an untuk seluruh umat manusia lintas zaman. Selama 23 tahun masa kenabian (13 tahun di Mekkah dan 10 tahun di Madinah), beliau menghadapi ujian paling paripurna: kehilangan orang-orang tercinta (Khadijah dan Abu Thalib), pemboikotan ekonomi selama tiga tahun, percobaan pembunuhan, hingga peperangan mempertahankan eksistensi umat. Di Madinah, beliau merancang Piagam Madinah—sebuah terobosan tata negara yang menyatukan berbagai suku dan agama dalam keadilan hukum. Puncaknya pada peristiwa Fathu Mekkah, beliau menunjukkan teladan kemenangan paling bermartabat dalam sejarah dunia dengan memberikan amnesti umum.',
    'Mengalami seluruh spektrum ujian kehidupan—yatim piatu, kemiskinan, penyiksaan, pengusiran, perang, hingga puncak kekuasaan—namun tetap menjaga akhlak paling mulia dan kasih sayang universal.',
    'Peradaban ilmu pengetahuan global (literasi Iqra), konstitusi masyarakat majemuk (Piagam Madinah), sistem ekonomi pasar beretika, pemuliaan hak perempuan, dan persaudaraan kemanusiaan universal.',
    'Dan tidaklah Kami mengutus kamu, melainkan untuk (menjadi) rahmat bagi semesta alam.',
    'QS. Al-Anbiya: 107',
    'Kepemimpinan puncak adalah perpaduan antara ketegasan prinsip dan kelapangan maaf. Nabi Muhammad SAW membuktikan bahwa mengubah masyarakat yang terpecah-belah menjadi mercusuar ilmu pengetahuan dunia dimulai dari revolusi literasi, keadilan sosial, dan keteladanan akhlak pribadi.',
    'Kisah Nabi Muhammad Shallallahu Alaihi Wasallam, Penutup Para Nabi dan Rahmat bagi Semesta Alam. Dijuluki Al-Amin karena kejujurannya, beliau memulai peradaban ilmu dari wahyu pertama Iqra. Meski mengalami penindasan berat di Mekkah, beliau membangun masyarakat damai lewat Piagam Madinah dan memaafkan seluruh musuhnya saat pembebasan kota Mekkah.',
    5
);

INSERT INTO public.civilization_timeline (era_label, title, description, sort_order) VALUES
('Nabi NUH AS', 'Banjir Besar & Kebangkitan Ulang Peradaban', 'Manusia memulai babak baru dari titik nol setelah banjir bah. Nabi Nuh mengajarkan kemurnian tauhid, teknologi perkapalan kayu, pelestarian satwa, dan pertanian awal.', 1),
('Nabi IBRAHIM AS', 'Dari Mesopotamia Menuju Pusat Ibadah Mekkah', 'Meruntuhkan budaya penyembahan berhala dengan logika, membangun kembali Ka''bah bersama Nabi Ismail, dan meletakkan fondasi kota suci Mekkah sebagai titik temu peradaban.', 2),
('Nabi MUSA AS', 'Pembebasan dari Perbudakan & Hukum Tertulis', 'Memimpin eksodus Bani Israil melintasi Laut Merah dari tirani Firaun di Mesir menuju Tanah Suci, serta menerima Taurat sebagai tonggak hukum tertulis.', 3),
('Nabi ISA AS', 'Revolusi Kasih Sayang di Era Kekaisaran Romawi', 'Menghadirkan cahaya empati, penyembuhan, kerendahan hati, dan pembelaan bagi kaum tertindas di tengah kekakuan hukum dan kekuasaan Romawi.', 4),
('Nabi MUHAMMAD SAW', 'Mekkah, Piagam Madinah & Peradaban Ilmu Dunia', 'Menyatukan suku-suku yang bertikai menjadi satu umat, melahirkan konstitusi majemuk Piagam Madinah, etika ekonomi adil, dan ledakan literasi ilmu pengetahuan dunia.', 5);

INSERT INTO public.quiz_questions (question, options, correct_index, explanation, points_reward, sort_order) VALUES
('Siapa rasul Ulul Azmi yang diberi mukjizat membelah Laut Merah saat dikejar pasukan Firaun?', '["Nabi Musa AS", "Nabi Isa AS", "Nabi Nuh AS", "Nabi Ibrahim AS"]'::jsonb, 0, 'Tepat! Atas izin Allah, tongkat Nabi Musa AS membelah Laut Merah menjadi jalan kering bagi Bani Israil.', 30, 1),
('Rasul manakah yang membangun kembali fondasi Ka''bah di Mekkah bersama putranya, Ismail?', '["Nabi Musa AS", "Nabi Ibrahim AS", "Nabi Muhammad SAW", "Nabi Nuh AS"]'::jsonb, 1, 'Benar! Nabi Ibrahim AS dan Nabi Ismail AS meninggikan fondasi Baitullah (Ka''bah) sebagai kiblat umat manusia.', 30, 2),
('Berapa lama Nabi Nuh AS berdakwah dengan penuh kesabaran kepada kaumnya sebelum peristiwa banjir besar?', '["100 Tahun", "500 Tahun", "950 Tahun", "40 Tahun"]'::jsonb, 2, 'Luar biasa! Dalam QS. Al-Ankabut ayat 14 disebutkan Nabi Nuh tinggal dan berdakwah selama 950 tahun.', 30, 3),
('Konstitusi tertulis pertama yang menyatukan berbagai suku dan agama secara damai dibuat oleh Nabi Muhammad SAW, yaitu...', '["Perjanjian Hudaibiyah", "Piagam Madinah", "Deklarasi Thaif", "Piagam Mekkah"]'::jsonb, 1, 'Hebat! Piagam Madinah menjadi tonggak konstitusi masyarakat majemuk pertama dalam sejarah peradaban.', 30, 4),
('Apa makna utama dari gelar "Ulul Azmi" yang diberikan kepada 5 rasul pilihan Allah?', '["Rasul yang memiliki kerajaan paling luas", "Rasul yang memiliki ketabahan, kesabaran, dan keteguhan hati luar biasa", "Rasul yang tidak pernah mengalami ujian", "Rasul yang paling kaya raya"]'::jsonb, 1, 'Sempurna! Ulul Azmi berarti pemilik keteguhan hati dan kesabaran tingkat tertinggi dalam mengemban risalah.', 30, 5),
('Mukjizat apa yang terjadi ketika Raja Namrud melemparkan Nabi Ibrahim AS ke dalam kobaran api raksasa?', '["Hujan salju turun memadamkan api", "Api berubah menjadi dingin dan menyelamatkan Nabi Ibrahim", "Nabi Ibrahim terbang ke langit", "Api berubah menjadi emas"]'::jsonb, 1, 'MasyaAllah benar! Allah berfirman agar api menjadi dingin dan penyelamat bagi Nabi Ibrahim AS.', 30, 6),
('Apa wahyu pertama yang diterima Nabi Muhammad SAW di Gua Hira yang menjadi fondasi peradaban ilmu?', '["Iqra (Bacalah!)", "Hijrahlah!", "Bangunlah masjid!", "Kumpulkan pasukan!"]'::jsonb, 0, 'Benar sekali! Perintah Iqra (Bacalah) memulai revolusi literasi dan ilmu pengetahuan Islam.', 30, 7);

INSERT INTO public.rewards_catalog (icon, name, rarity, description, bonus_points) VALUES
('🧭', 'Kompas Penjelajah Gurun', 'Common', 'Penunjuk arah bagi petualang sejati yang gemar membaca sejarah.', 15),
('📜', 'Gulungan Perkamen Hikmah', 'Common', 'Catatan kuno berisi kutipan bijak dari para ulama dan sejarawan.', 20),
('⛵', 'Miniatur Bahtera Nuh', 'Rare', 'Simbol kesabaran 950 tahun dan keteguhan memegang kebenaran.', 35),
('🕯️', 'Lentera Gua Hira', 'Rare', 'Cahaya ilmu pengetahuan yang menerangi kegelapan zaman.', 40),
('🪄', 'Replika Tongkat Tursina', 'Epic', 'Lambang keberanian membela kebenaran di hadapan penguasa zalim.', 60),
('🕋', 'Kunci Emas Baitullah', 'Epic', 'Penghargaan atas ketulusan tauhid dan pengorbanan seperti keluarga Ibrahim.', 75),
('👑', 'Mahkota Sang Penjaga Peradaban', 'Legendary', 'Harta karun tertinggi! Kamu telah menguasai kisah 5 Rasul Ulul Azmi dengan gemilang.', 120);
