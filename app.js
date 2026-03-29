const express = require('express');
const mysql = require('mysql2');
const axios = require('axios');
const session = require('express-session');
const app = express();

app.set('view engine', 'ejs');
app.use(express.static('public'));
app.use(express.urlencoded({ extended: true }));

// Sesiuni (Login + Coș)
app.use(session({
    secret: 'pink_luxury_secret',
    resave: false,
    saveUninitialized: true
}));

// Conexiune Bază de Date
const db = mysql.createConnection({
    host: 'localhost', 
    user: 'root', 
    password: 'ParolaSQLpa55', 
    database: 'magazinCD', 
    multipleStatements: true
});

// Middleware Global (Meniu Genuri + User + Cart Count)
app.use((req, res, next) => {
    res.locals.user = req.session.user || null;
    res.locals.cartCount = req.session.cart ? req.session.cart.length : 0;
    db.query('SELECT * FROM GEN', (err, results) => {
        res.locals.menuGenuri = results || [];
        next();
    });
});

// Funcție Helper pentru coperți iTunes
async function getArt(titlu) {
    try {
        const r = await axios.get(`https://itunes.apple.com/search?term=${encodeURIComponent(titlu)}&entity=album&limit=1`);
        return r.data.results.length > 0 ? r.data.results[0].artworkUrl100.replace('100x100bb', '600x600bb') : 'https://via.placeholder.com/600';
    } catch { return 'https://via.placeholder.com/600'; }
}

// --- RUTE FRONTEND ---

// 1. HOME + SORTARE + CĂUTARE
app.get('/', (req, res) => {
    const search = req.query.search;
    const sort = req.query.sort;
    let sql = 'SELECT * FROM PRODUS_MUZICAL';
    
    if(search) sql += ` WHERE titlu_produs LIKE '%${search}%'`;
    
    if(sort === 'pret_asc') sql += ' ORDER BY pret_unitate ASC';
    else if(sort === 'pret_desc') sql += ' ORDER BY pret_unitate DESC';
    else if(sort === 'nume') sql += ' ORDER BY titlu_produs ASC';

    db.query(sql, async (err, results) => {
        const produse = await Promise.all(results.map(async p => { p.imagine_url = await getArt(p.titlu_produs); return p; }));
        res.render('index', { produse, titluPagina: search ? `Căutare: ${search}` : 'Toate Albumele' });
    });
});

// 2. DETALII PRODUS (7 Tabele JOIN - Cerința Complexă)
app.get('/produs/:id', (req, res) => {
    const sql = `SELECT p.*, c.nume_casa, c.oras_sediu, c.telefon_contact as tel_casa, a.nume_scena, a.tara_origine, ang.nume_angajat, ang.prenume_angajat, ang.functie, g.nume_gen 
                 FROM PRODUS_MUZICAL p 
                 LEFT JOIN LANSARE_PRODUS_MUZICAL lpm ON p.id_produs_muzical = lpm.id_produs_muzical 
                 LEFT JOIN ARTIST a ON lpm.id_artist = a.id_artist 
                 LEFT JOIN CASA_DE_DISCURI c ON a.id_casa = c.id_casa 
                 LEFT JOIN PRODUS_GEN pg ON p.id_produs_muzical = pg.id_produs_muzical 
                 LEFT JOIN GEN g ON pg.id_gen = g.id_gen 
                 LEFT JOIN ANGAJAT ang ON g.id_angajat = ang.id_angajat 
                 WHERE p.id_produs_muzical = ? LIMIT 1`;
    db.query(sql, [req.params.id], async (err, results) => {
        if (!results.length) return res.redirect('/');
        const p = results[0];
        p.imagine_url = await getArt(p.titlu_produs);
        res.render('detalii', { p });
    });
});

// Alte Rute Simple
app.get('/gen/:id', (req, res) => {
    const sql = `SELECT p.*, g.nume_gen FROM PRODUS_MUZICAL p JOIN PRODUS_GEN pg ON p.id_produs_muzical = pg.id_produs_muzical JOIN GEN g ON pg.id_gen = g.id_gen WHERE g.id_gen = ?`;
    db.query(sql, [req.params.id], async (err, results) => {
        const produse = await Promise.all(results.map(async p => { p.imagine_url = await getArt(p.titlu_produs); return p; }));
        res.render('index', { produse, titluPagina: results.length ? `Gen: ${results[0].nume_gen}` : 'Gen Muzical' });
    });
});

app.get('/artist/:id', (req, res) => {
    const sql = `SELECT p.*, a.nume_scena FROM PRODUS_MUZICAL p JOIN LANSARE_PRODUS_MUZICAL lpm ON p.id_produs_muzical = lpm.id_produs_muzical JOIN ARTIST a ON lpm.id_artist = a.id_artist WHERE a.id_artist = ?`;
    db.query(sql, [req.params.id], async (err, results) => {
        const produse = await Promise.all(results.map(async p => { p.imagine_url = await getArt(p.titlu_produs); return p; }));
        res.render('index', { produse, titluPagina: results.length ? `Discografie: ${results[0].nume_scena}` : 'Artist' });
    });
});

app.get('/artisti', (req, res) => { db.query('SELECT a.*, c.nume_casa FROM ARTIST a LEFT JOIN CASA_DE_DISCURI c ON a.id_casa = c.id_casa GROUP BY a.id_artist', (err, r) => res.render('artisti', { artisti: r })); });
app.get('/contact', (req, res) => { db.query('SELECT * FROM ANGAJAT', (err, r) => res.render('contact', { angajati: r })); });

// --- COȘ & COMENZI ---
app.get('/cart', (req, res) => {
    if (!req.session.cart || !req.session.cart.length) return res.render('cart', { produse: [], total: 0 });
    const ids = req.session.cart.join(',');
    db.query(`SELECT * FROM PRODUS_MUZICAL WHERE id_produs_muzical IN (${ids})`, async (err, r) => {
        let total = 0;
        const produse = await Promise.all(r.map(async p => { p.imagine_url = await getArt(p.titlu_produs); total += parseFloat(p.pret_unitate); return p; }));
        res.render('cart', { produse, total });
    });
});
app.post('/add-cart', (req, res) => { if (!req.session.cart) req.session.cart = []; req.session.cart.push(req.body.id); const backURL = req.header('Referer') || '/'; res.redirect(backURL); });
app.post('/comanda', (req, res) => {
    if (!req.session.user) return res.send('<script>alert("Trebuie să te loghezi!"); window.location="/login";</script>');
    if (!req.session.cart || !req.session.cart.length) return res.redirect('/cart');
    const ids = req.session.cart;
    db.query(`SELECT * FROM PRODUS_MUZICAL WHERE id_produs_muzical IN (${ids.join(',')})`, (err, produseDB) => {
        let total = 0; let finalItems = {};
        ids.forEach(id => { const p = produseDB.find(x => x.id_produs_muzical == id); if(p) { total += parseFloat(p.pret_unitate); finalItems[id] = finalItems[id] ? { ...finalItems[id], qty: finalItems[id].qty + 1 } : { price: p.pret_unitate, qty: 1 }; } });
        const sqlOrder = `INSERT INTO COMANDA (id_client, data_comenzii, status_comanda, total_comanda, metoda_plata) VALUES (?, NOW(), 'Noua', ?, ?)`;
        db.query(sqlOrder, [req.session.user.id_client, total, req.body.metoda_plata], (err, result) => {
            if(err) throw err; const orderId = result.insertId; const details = Object.entries(finalItems).map(([pid, info]) => [orderId, pid, info.qty, info.price, info.price * info.qty]);
            db.query(`INSERT INTO DETALII_COMANDA (id_comanda, id_produs_muzical, cantitate, pret_unitate_vanzare, subtotal_linie) VALUES ?`, [details], () => { req.session.cart = []; res.render('success', { idComanda: orderId, total }); });
        });
    });
});

// --- AUTH ---
app.get('/login', (req, res) => res.render('login'));
app.post('/login', (req, res) => { db.query('SELECT * FROM CLIENT WHERE email = ? AND parola = ?', [req.body.email, req.body.parola], (err, r) => { if (r.length) { req.session.user = r[0]; res.redirect('/'); } else res.redirect('/login'); }); });
app.post('/register', (req, res) => { db.query('INSERT INTO CLIENT (nume, prenume, email, telefon, adresa_livrare, parola, data_inregistrare, status_newsletter) VALUES (?,?,?,?,?,?,NOW(),1)', [req.body.nume, req.body.prenume, req.body.email, req.body.telefon, req.body.adresa, req.body.parola], () => res.redirect('/login')); });
app.get('/logout', (req, res) => { req.session.destroy(); res.redirect('/'); });


// --- ADMIN SECȚIUNEA 1: SPECIFICĂ (Comenzi, Statistici) ---

app.get('/admin/comenzi', (req, res) => {
    const sql = `
        SELECT c.*, cl.nume, cl.prenume, cl.email, cl.adresa_livrare FROM COMANDA c JOIN CLIENT cl ON c.id_client = cl.id_client ORDER BY c.data_comenzii DESC;
        SELECT * FROM V_CLIENTI_NEWSLETTER;
        SELECT * FROM V_TOP_GENURI;
    `;
    db.query(sql, (err, r) => {
        if(err) { console.log(err); return res.send("Eroare SQL: " + err.message); }
        res.render('admin_comenzi', { comenzi: r[0], viewClienti: r[1], viewGenuri: r[2] });
    });
});

app.post('/admin/delete-comanda', (req, res) => {
    db.query('DELETE FROM COMANDA WHERE id_comanda = ?', [req.body.id], (err) => {
        if(err) console.log(err);
        res.redirect('/admin/comenzi');
    });
});

app.get('/admin/comanda/:id', (req, res) => { db.query(`SELECT dc.*, p.titlu_produs FROM DETALII_COMANDA dc JOIN PRODUS_MUZICAL p ON dc.id_produs_muzical = p.id_produs_muzical WHERE dc.id_comanda = ?`, [req.params.id], (err, r) => res.render('admin_detalii_comanda', { produse: r, idComanda: req.params.id })); });

app.get('/stats', (req, res) => {
    const sql = `
        SELECT status_comanda, COUNT(*) as nr, SUM(total_comanda) as bani FROM COMANDA GROUP BY status_comanda;
        SELECT g.nume_gen, COUNT(pg.id_produs_muzical) as total FROM GEN g LEFT JOIN PRODUS_GEN pg ON g.id_gen = pg.id_gen GROUP BY g.id_gen HAVING total > 2;
        SELECT cl.nume, cl.prenume, SUM(c.total_comanda) as cheltuit FROM CLIENT cl JOIN COMANDA c ON cl.id_client = c.id_client GROUP BY cl.id_client ORDER BY cheltuit DESC LIMIT 5;
    `;
    db.query(sql, (err, r) => res.render('stats', { vanzari: r[0], genuri: r[1], topClienti: r[2] }));
});


// --- ADMIN SECȚIUNEA 2: UNIVERSALĂ (CRUD pe orice tabel) ---

const pkMap = {
    'PRODUS_MUZICAL': 'id_produs_muzical',
    'ARTIST': 'id_artist',
    'CASA_DE_DISCURI': 'id_casa',
    'GEN': 'id_gen',
    'CLIENT': 'id_client',
    'COMANDA': 'id_comanda',
    'ANGAJAT': 'id_angajat',
    'DETALII_COMANDA': 'id_comanda', 
    'LANSARE_PRODUS_MUZICAL': 'id_artist',
    'PRODUS_GEN': 'id_produs_muzical'
};

// LISTARE + SORTARE
app.get('/admin/db', (req, res) => {
    const tables = Object.keys(pkMap);
    const selectedTable = req.query.table || 'PRODUS_MUZICAL';
    const sortCol = req.query.sort || pkMap[selectedTable];
    const sortDir = req.query.dir || 'ASC';

    const sql = `SELECT * FROM ${selectedTable} ORDER BY ${sortCol} ${sortDir}`;
    
    db.query(sql, (err, results) => {
        if(err) return res.send("Eroare SQL: " + err.message);
        
        res.render('admin_db', { 
            tables, 
            selectedTable, 
            data: results, 
            columns: results.length > 0 ? Object.keys(results[0]) : [],
            pk: pkMap[selectedTable],
            sortCol,
            sortDir
        });
    });
});

// STERGERE (DELETE)
app.post('/admin/db/delete', (req, res) => {
    const table = req.body.table;
    const pk = req.body.pk;
    const id = req.body.id;

    if(!table || !pk || !id) return res.send("Date insuficiente pentru ștergere.");

    const sql = `DELETE FROM ${table} WHERE ${pk} = ?`;
    db.query(sql, [id], (err) => {
        if(err) return res.send("Eroare la ștergere (FK Constraint?): " + err.message);
        res.redirect(`/admin/db?table=${table}`);
    });
});

// EDITARE (GET - Afișează formularul)
app.get('/admin/db/edit', (req, res) => {
    const table = req.query.table;
    const pk = req.query.pk;
    const id = req.query.id;

    const sql = `SELECT * FROM ${table} WHERE ${pk} = ?`;
    
    db.query(sql, [id], (err, results) => {
        if(err) return res.send("Eroare: " + err.message);
        
        // Trimitem datele către pagina de editare
        res.render('admin_edit', {
            table: table,
            pk: pk,
            id: id,
            row: results[0]
        });
    });
});

// UPDATE (POST - Salvează datele)
app.post('/admin/db/update', (req, res) => {
    const table = req.body.table_hidden; 
    const pk = req.body.pk_hidden;      
    const id = req.body.id_hidden;       
    
    const updates = { ...req.body };
    
    // Curățăm obiectul de câmpurile tehnice
    delete updates.table_hidden;
    delete updates.pk_hidden;
    delete updates.id_hidden;

    const sql = `UPDATE ${table} SET ? WHERE ${pk} = ?`;

    db.query(sql, [updates, id], (err) => {
        if(err) return res.send("Eroare la update: " + err.message);
        res.redirect(`/admin/db?table=${table}`);
    });
});



app.get('/raport-complex', (req, res) => {
    const sql = `
        SELECT 
            a.nume_scena, 
            p.titlu_produs, 
            g.nume_gen, 
            p.pret_unitate,
            c.nume_casa
        FROM PRODUS_MUZICAL p
        JOIN LANSARE_PRODUS_MUZICAL l ON p.id_produs_muzical = l.id_produs_muzical
        JOIN ARTIST a ON l.id_artist = a.id_artist
        JOIN PRODUS_GEN pg ON p.id_produs_muzical = pg.id_produs_muzical
        JOIN GEN g ON pg.id_gen = g.id_gen
        JOIN CASA_DE_DISCURI c ON a.id_casa = c.id_casa
        WHERE g.nume_gen = 'Rock' 
          AND p.pret_unitate > 50
    `;

    db.query(sql, (err, results) => {
        if(err) throw err;
        res.render('raport', { data: results });
    });
});
   // --- RUTA NEWSLETTER ---
app.get('/newsletter', (req, res) => {
    // 1. Nu folosim 'async' aici
    const sql = `
        SELECT id_client, nume, prenume, email, data_inregistrare 
        FROM CLIENT 
        WHERE status_newsletter = 1
    `;

    // 2. Folosim db.query cu callback (funcție), nu await
    db.query(sql, (err, results) => {
        if (err) {
            console.error("Eroare SQL:", err);
            return res.status(500).send("Eroare la baza de date");
        }
        
        // 3. Randăm pagina cu rezultatele primite
        res.render('newsletter', { abonati: results });
    });
});
// --- RUTA COMPLEXĂ (VIEW + GROUP BY + HAVING) ---
app.get('/top-genuri', (req, res) => {
    // Interogarea exactă cerută de tine
    const sql = `
        SELECT g.nume_gen, COUNT(pg.id_produs_muzical) as total 
        FROM GEN g 
        LEFT JOIN PRODUS_GEN pg ON g.id_gen = pg.id_gen 
        GROUP BY g.id_gen 
        HAVING total > 2
    `;

    db.query(sql, (err, results) => {
        if (err) {
            console.error(err);
            return res.send("Eroare SQL: " + err.message);
        }
        res.render('top_genuri', { genuri: results });
    });
});



app.listen(3000, () => console.log('🚀 PROIECT COMPLET: http://localhost:3000'));