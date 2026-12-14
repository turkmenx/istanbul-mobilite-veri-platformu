-- Adım 1. lake.gold.kopru_haftalik tablosu
CREATE OR REPLACE TABLE lake.gold.kopru_haftalik USING iceberg AS
SELECT 
    b.kopru, b.tarih, b.saat, b.ort_arac, 
    g.ort_arac AS gecen_hafta, 
    round(b.ort_arac - g.ort_arac, 1) AS fark
FROM lake.gold.kopru_saatlik b
JOIN lake.gold.kopru_saatlik g 
  ON b.kopru = g.kopru AND b.saat = g.saat AND g.tarih = date_sub(b.tarih, 7);

-- Adım 2. Bakım ekibinin sorusu
SELECT 
    kopru, 
    round(avg(abs(fark)), 1) AS ort_oynama
FROM lake.gold.kopru_haftalik
WHERE saat = 3
GROUP BY kopru
ORDER BY ort_oynama DESC;

-- Performans notu.
-- 1. Cevap: Spark, tablo boyutu 10MB broadcast eşiğini aştığı için SortMergeJoin stratejisini seçti.
-- 2. Cevap: Tablo 1 dosyadan oluşuyor. Tablo boyutu çok küçük olduğu için partition eklemezdim.
-- 3. Cevap: Adım 2'nin sonucunda ort_oynama değeri en yüksek olan köprü, geçen haftanın trafiğine en az güvenilecek köprüdür.
