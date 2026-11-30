// 10. Hafta VoltRide - Her sorguyu AYRI çalıştırın.
// Hazırlık: Eksik düğümleri tamamlamak için (mevcut özellikleri korur).
UNWIND [{id:1,ad:'Ayşe',sehir:'Bursa'},{id:2,ad:'Mehmet',sehir:'İstanbul'},{id:3,ad:'Zeynep',sehir:'Bursa'}] AS x
MERGE (m:Musteri {musteri_id:x.id}) ON CREATE SET m.ad=x.ad,m.sehir=x.sehir;
UNWIND [{id:'U101',ad:'City X1',fiyat:25000,stok:12},{id:'U102',ad:'Sport X2',fiyat:35000,stok:4},{id:'U103',ad:'Sport X3',fiyat:42000,stok:3}] AS x
MERGE (u:Urun {urun_id:x.id}) ON CREATE SET u.ad=x.ad,u.fiyat=x.fiyat,u.stok=x.stok;
UNWIND [{id:1,ad:'Şehir'},{id:2,ad:'Performans'}] AS x
MERGE (k:Kategori {kategori_id:x.id}) ON CREATE SET k.ad=x.ad;
MATCH (n) RETURN n;
// CREATE-MERGE gösterimi: CREATE iki kez, MERGE üç kez çalıştırılır.
CREATE (m:DemoMusteri {id:1,ad:'Ali'}) RETURN m;
MATCH (m:DemoMusteri) RETURN m;
MATCH (m:DemoMusteri) RETURN count(m) AS Dugum_Sayisi;
MATCH (m:DemoMusteri) DETACH DELETE m;
MERGE (m:DemoMusteri {id:1,ad:'Ali'}) RETURN m;
MATCH (m:DemoMusteri) RETURN count(m) AS Dugum_Sayisi;
MERGE (m:DemoMusteri {id:1,ad:'Ahmet'}) RETURN m;
MERGE (m:DemoMusteri {id:2}) SET m.ad='Mehmet' RETURN m;
MATCH (m:DemoMusteri) DETACH DELETE m;
// Filtreleme
MATCH (m:Musteri) WHERE m.sehir='Bursa' RETURN m.ad,m.sehir;
MATCH (u:Urun) WHERE u.stok < 5 RETURN u.ad,u.stok ORDER BY u.stok;
MATCH (u:Urun) RETURN u.ad,u.fiyat ORDER BY u.fiyat DESC LIMIT 2;
MATCH (m:Musteri) RETURN DISTINCT m.sehir AS Sehir;
// İlişki oluşturma
MATCH (m:Musteri {musteri_id:1}) MATCH (u:Urun {urun_id:'U101'}) CREATE (m)-[r:SATIN_ALDI]->(u) RETURN m,r,u;
MATCH (u:Urun {urun_id:'U101'}) MATCH (k:Kategori {kategori_id:1}) CREATE (u)-[r:AIT]->(k) RETURN u,r,k;
// UNWIND
UNWIND ['Kask','Kilit','Eldiven'] AS isim RETURN isim;
UNWIND ['Kask','Kilit','Eldiven'] AS isim MERGE (u:DemoUrun {ad:isim}) RETURN u;
MATCH (u:DemoUrun) DETACH DELETE u;
UNWIND [[1,'U102'],[2,'U101'],[3,'U103']] AS satir
MATCH (m:Musteri {musteri_id:satir[0]}) MATCH (u:Urun {urun_id:satir[1]}) MERGE (m)-[:SATIN_ALDI]->(u);
UNWIND [['U102',2],['U103',2]] AS satir
MATCH (u:Urun {urun_id:satir[0]}) MATCH (k:Kategori {kategori_id:satir[1]}) MERGE (u)-[:AIT]->(k);
MATCH (a)-[r]->(b) RETURN a,r,b;
// İlişki özellikleri: sentetik adetler
MATCH (:Musteri {musteri_id:1})-[r:SATIN_ALDI]->(:Urun {urun_id:'U101'}) SET r.adet=2 RETURN r;
MATCH (:Musteri)-[r:SATIN_ALDI]->(:Urun) WHERE r.adet IS NULL SET r.adet=1;
// Sorgulama
MATCH (m:Musteri)-[:SATIN_ALDI]->(u:Urun) RETURN m.ad AS Musteri,u.ad AS Urun;
MATCH (m:Musteri)-[r:SATIN_ALDI]->(u:Urun) WHERE m.ad='Ayşe' RETURN m,r,u;
MATCH (m:Musteri)-[:SATIN_ALDI]->(u:Urun {urun_id:'U101'}) RETURN m.ad,m.sehir;
MATCH (m:Musteri)-[:SATIN_ALDI]->(u:Urun)-[:AIT]->(k:Kategori) WHERE k.ad='Performans' RETURN m.ad,u.ad,k.ad;
MATCH (a:Musteri)-[:SATIN_ALDI]->(u:Urun)<-[:SATIN_ALDI]-(b:Musteri) WHERE a.musteri_id < b.musteri_id RETURN DISTINCT a.ad,b.ad,u.ad;
MATCH (m:Musteri)-[r:SATIN_ALDI]->(u:Urun) RETURN m.ad,u.ad,r.adet,r.adet*u.fiyat AS Tahmini_Tutar;
// Güncelleme ve silme
MATCH (u:Urun {urun_id:'U101'}) SET u.stok=10 RETURN u.ad,u.stok;
MATCH (u:Urun {urun_id:'U101'}) SET u.stok=12;
MATCH (m:Musteri {musteri_id:1}) SET m.telefon='5550000000' RETURN m;
MATCH (m:Musteri {musteri_id:1}) REMOVE m.telefon RETURN m;
MERGE (m:DemoMusteri {id:99,ad:'Deneme'}) RETURN m;
MATCH (m:DemoMusteri {id:99}) DELETE m;
MERGE (m:DemoMusteri {id:99}) MERGE (u:DemoUrun {ad:'Kask'}) MERGE (m)-[:DEMO_SATIN_ALDI]->(u) RETURN m,u;
MATCH (:DemoMusteri)-[r:DEMO_SATIN_ALDI]->(:DemoUrun) DELETE r;
MATCH (m:DemoMusteri {id:99}) MATCH (u:DemoUrun {ad:'Kask'}) MERGE (m)-[:DEMO_SATIN_ALDI]->(u);
MATCH (m:DemoMusteri) DETACH DELETE m;
MATCH (u:DemoUrun) DETACH DELETE u;
// Bütünleşik yönetici talepleri - çözümler
MATCH (u:Urun)-[:AIT]->(k:Kategori) WHERE u.stok < 5 RETURN u.ad,k.ad,u.stok ORDER BY u.stok;
MATCH (m:Musteri)-[r:SATIN_ALDI]->(u:Urun)-[:AIT]->(k:Kategori) WHERE m.sehir='Bursa' AND k.ad='Performans' RETURN m.ad,u.ad,r.adet;
MATCH (m:Musteri)-[:SATIN_ALDI]->(u:Urun) WITH u,count(DISTINCT m) AS MusteriSayisi WHERE MusteriSayisi>=2 RETURN u.ad,MusteriSayisi;
MATCH (m:Musteri)-[r:SATIN_ALDI]->(u:Urun) RETURN m.ad AS Musteri,sum(r.adet*u.fiyat) AS Tahmini_Tutar ORDER BY Tahmini_Tutar DESC;
