DROP DATABASE IF EXISTS magazinCD;
CREATE DATABASE magazinCD;
USE magazinCD;
-- CREAREA TABELELOR 


/* 1. ANGAJAT */
CREATE TABLE ANGAJAT (
    id_angajat INT PRIMARY KEY AUTO_INCREMENT,
    nume_angajat VARCHAR(255) NOT NULL,
    prenume_angajat VARCHAR(255) NOT NULL,
    functie VARCHAR(255) NOT NULL,
    data_angajare DATE
);

/* 2. CASA_DE_DISCURI */
CREATE TABLE CASA_DE_DISCURI (
    id_casa INT PRIMARY KEY AUTO_INCREMENT,
    nume_casa VARCHAR(255) NOT NULL,
    adresa_sediu VARCHAR(255),
    oras_sediu VARCHAR(255),
    telefon_contact VARCHAR(255) NOT NULL,
    an_infiintare INT,
    CHECK (an_infiintare > 1850)
);

/* 3. GEN */
CREATE TABLE GEN (
    id_gen INT PRIMARY KEY AUTO_INCREMENT,
    nume_gen VARCHAR(255) NOT NULL,
    subgen VARCHAR(255),
    id_angajat INT,
    FOREIGN KEY (id_angajat) REFERENCES ANGAJAT(id_angajat) ON DELETE SET NULL
);

/* 4. ARTIST */
CREATE TABLE ARTIST (
    id_artist INT PRIMARY KEY AUTO_INCREMENT,
    nume_scena VARCHAR(255) NOT NULL,
    nume_real VARCHAR(255),
    prenume_real VARCHAR(255),
    tara_origine VARCHAR(255),
    data_nasterii DATE,
    id_casa INT,
    FOREIGN KEY (id_casa) REFERENCES CASA_DE_DISCURI(id_casa) ON DELETE SET NULL
);

/* 5. PRODUS_MUZICAL */
CREATE TABLE PRODUS_MUZICAL (
    id_produs_muzical INT PRIMARY KEY AUTO_INCREMENT,
    titlu_produs VARCHAR(255) NOT NULL UNIQUE,
    tip_produs VARCHAR(255) NOT NULL,
    format_disponibil VARCHAR(255),
    data_lansarii DATE,
    pret_unitate DECIMAL(10,2) NOT NULL,
    nr_piese INT,
    CHECK (pret_unitate > 0),
    CHECK (nr_piese > 0)
);

/* 6. CLIENT  */
CREATE TABLE CLIENT (
    id_client INT PRIMARY KEY AUTO_INCREMENT,
    nume VARCHAR(255) NOT NULL,
    prenume VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    telefon VARCHAR(15) NOT NULL,
    adresa_livrare VARCHAR(255) NOT NULL,
    status_newsletter INT,
    data_inregistrare DATE,
    CHECK (status_newsletter IN (0, 1)), 
    CHECK (LENGTH(telefon) = 10)
);

/* 7. COMANDA */
CREATE TABLE COMANDA (
    id_comanda INT PRIMARY KEY AUTO_INCREMENT,
    id_client INT NOT NULL,
    data_comenzii DATE NOT NULL,
    status_comanda VARCHAR(50),
    total_comanda DECIMAL(10,2) DEFAULT 0,
    metoda_plata VARCHAR(255),
    FOREIGN KEY (id_client) REFERENCES CLIENT(id_client) ON DELETE CASCADE,
    CHECK (total_comanda >= 0)
);

/* --- TABELE DE ASOCIERE --- */

/* 8. LANSARE_PRODUS_MUZICAL */
CREATE TABLE LANSARE_PRODUS_MUZICAL (
    id_artist INT,
    id_produs_muzical INT,
    rol_participare VARCHAR(255),
    data_inregistrare DATE,
    PRIMARY KEY (id_artist, id_produs_muzical),
    FOREIGN KEY (id_artist) REFERENCES ARTIST(id_artist) ON DELETE CASCADE,
    FOREIGN KEY (id_produs_muzical) REFERENCES PRODUS_MUZICAL(id_produs_muzical) ON DELETE CASCADE
);

/* 9. PRODUS_GEN */
CREATE TABLE PRODUS_GEN (
    id_gen INT,
    id_produs_muzical INT,
    gen_principal VARCHAR(50),
    PRIMARY KEY (id_gen, id_produs_muzical),
    FOREIGN KEY (id_gen) REFERENCES GEN(id_gen) ON DELETE CASCADE,
    FOREIGN KEY (id_produs_muzical) REFERENCES PRODUS_MUZICAL(id_produs_muzical) ON DELETE CASCADE
);

/* 10. DETALII_COMANDA */
CREATE TABLE DETALII_COMANDA (
    id_comanda INT,
    id_produs_muzical INT,
    cantitate INT NOT NULL,
    pret_unitate_vanzare DECIMAL(10,2) NOT NULL,
    subtotal_linie DECIMAL(10,2),
    PRIMARY KEY (id_comanda, id_produs_muzical),
    FOREIGN KEY (id_comanda) REFERENCES COMANDA(id_comanda) ON DELETE CASCADE,
    FOREIGN KEY (id_produs_muzical) REFERENCES PRODUS_MUZICAL(id_produs_muzical) ON DELETE CASCADE,
    CHECK (cantitate > 0),
    CHECK (pret_unitate_vanzare > 0)
);
/* 1. ANGAJAT */
INSERT INTO ANGAJAT (nume_angajat, prenume_angajat, functie, data_angajare) VALUES 
('Popescu', 'Ion', 'Manager General', '2020-01-15'),
('Ionescu', 'Maria', 'Expert Rock', '2021-03-10'),
('Georgescu', 'Andrei', 'Expert Pop', '2021-05-20'),
('Dumitrescu', 'Elena', 'Expert Hip-Hop', '2022-02-14'),
('Radu', 'Mihai', 'Expert Jazz/Clasic', '2022-06-01'),
('Stan', 'Ana', 'Expert Electronic', '2023-01-10'),
('Moldovan', 'Cristian', 'Expert Alternative', '2023-03-15'),
('Toma', 'Diana', 'Expert Oldies', '2023-07-01'),
('Enache', 'Florin', 'Expert Rap', '2023-09-20'),
('Marin', 'Gabriela', 'Asistent Vanzari', '2023-11-05'),
('Dutescu', 'Anda Elena', 'Specialist IT', '2023-11-25'),
('Vasilescu', 'Victor', 'Paznic', '2020-05-01'),
('Mihailescu', 'Ioana', 'HR Manager', '2021-01-10'),
('Constantin', 'Robert', 'Logistică', '2022-08-15'),
('Diaconu', 'Sofia', 'Casier', '2023-02-20'),
('Petrescu', 'Vlad', 'Casier', '2023-04-10'),
('Lupu', 'Camelia', 'Curatenie', '2020-02-01'),
('Nistor', 'Alexandru', 'Expert K-Pop', '2023-06-01'),
('Oprea', 'Mircea', 'Expert Latino', '2023-07-15'),
('Serban', 'Laura', 'Marketing', '2021-09-01');

/* 2. CASA_DE_DISCURI  */
INSERT INTO CASA_DE_DISCURI (nume_casa, adresa_sediu, oras_sediu, telefon_contact, an_infiintare) VALUES 
('Roc Nation', '1411 Broadway', 'New York', '0212555001', 2008),
('Def Jam', '1755 Broadway', 'New York', '0212555002', 1984),
('Aftermath', '2220 Colorado Ave', 'Santa Monica', '0212555003', 1996),
('Columbia Records', '25 Madison Ave', 'New York', '0212555004', 1889),
('XO Records', 'Toronto HQ', 'Toronto', '0212555005', 2012),
('EMI', 'Wright Lane', 'London', '0212555006', 1931),
('RCA Records', '25 Madison Ave', 'New York', '0212555007', 1901),
('Virgin Records', 'Hollywood Blvd', 'Los Angeles', '0212555008', 1972),
('Interscope', '2220 Colorado Ave', 'Santa Monica', '0212555009', 1990),
('Atlantic', '1633 Broadway', 'New York', '0212555010', 1947),
('Motown', 'West Grand Blvd', 'Detroit', '0212555011', 1959),
('Blue Note', 'Capitol Tower', 'Los Angeles', '0212555012', 1939),
('Sub Pop', '4th Ave', 'Seattle', '0212555013', 1986),
('Big Hit Music', 'Yongsan', 'Seoul', '0212555014', 2005),
('Parkwood', 'Times Square', 'New York', '0212555015', 2010),
('Parlophone', 'Wright Lane', 'London', '0212555016', 1896),
('Death Row', 'Wilshire Blvd', 'Los Angeles', '0212555017', 1991),
('Top Dawg Ent', 'Carson', 'California', '0212555018', 2004),
('Rimas Ent', 'San Juan', 'Puerto Rico', '0212555019', 2014),
('Blackened', 'San Rafael', 'California', '0212555020', 2012),
('Sun Records', 'Union Ave', 'Memphis', '0212555021', 1952),
('Harvest Records', 'London', 'UK', '0212555022', 1969),
('Island Records', 'Jamaica', 'Kingston', '0212555023', 1959),
('Warp Records', 'Sheffield', 'UK', '0212555024', 1989),
('Deutsche Grammophon', 'Berlin', 'Germania', '0212555025', 1898),
('Epic Records', 'New York', 'USA', '0212555026', 1953),
('Sire Records', 'New York', 'USA', '0212555027', 1966),
('Cactus Jack', 'Houston', 'USA', '0212555028', 2017),
('Domino', 'London', 'UK', '0212555029', 1993),
('Asylum', 'Los Angeles', 'USA', '0212555030', 1971);

/* 3. CLIENT */
INSERT INTO CLIENT (nume, prenume, email, telefon, adresa_livrare, data_inregistrare, status_newsletter) VALUES 
('Albu', 'Marius', 'marius.albu@gmail.com', '0744111222', 'Str. Lalelelor 1', '2024-01-01', 1),
('Barbu', 'Alina', 'alina.barbu@yahoo.com', '0744222333', 'Str. Rozelor 2', '2024-01-02', 0),
('Coman', 'Dan', 'dan.coman@gmail.com', '0744333444', 'Str. Pacii 3', '2024-01-03', 1),
('Dinu', 'Carmen', 'carmen.dinu@outlook.com', '0744444555', 'Str. Unirii 4', '2024-01-04', 1),
('Ene', 'George', 'george.ene@gmail.com', '0744555666', 'Str. Libertatii 5', '2024-01-05', 0),
('Florea', 'Ioana', 'ioana.florea@yahoo.com', '0744666777', 'Str. Garii 6', '2024-01-06', 0),
('Gheorghe', 'Vasile', 'vasile.gh@gmail.com', '0744777888', 'Str. Mare 7', '2024-01-07', 1),
('Horea', 'Simona', 'simona.h@gmail.com', '0744888999', 'Str. Mica 8', '2024-01-08', 0),
('Ilie', 'Adrian', 'adrian.ilie@yahoo.com', '0744999000', 'Str. Noua 9', '2024-01-09', 1),
('Luca', 'Bianca', 'bianca.luca@gmail.com', '0744000111', 'Str. Veche 10', '2024-01-10', 1),
('Matei', 'Cristina', 'cristina.m@gmail.com', '0755111222', 'Bd. Dacia 20', '2024-01-11', 1),
('Negoita', 'Paul', 'paul.negoita@yahoo.com', '0755222333', 'Str. Viilor 5', '2024-01-12', 0),
('Olaru', 'Elena', 'elena.olaru@gmail.com', '0755333444', 'Str. Soarelui 2', '2024-01-13', 1),
('Pana', 'Tudor', 'tudor.pana@outlook.com', '0755444555', 'Str. Lunii 9', '2024-01-14', 0),
('Radulescu', 'Oana', 'oana.rad@gmail.com', '0755555666', 'Aleea Parcului 1', '2024-01-15', 1),
('Sandu', 'Mihai', 'mihai.sandu@yahoo.com', '0755666777', 'Str. Florilor 3', '2024-01-16', 0),
('Teodorescu', 'Ana', 'ana.teo@gmail.com', '0755777888', 'Bd. Eroilor 15', '2024-01-17', 1),
('Ungureanu', 'Vlad', 'vlad.u@gmail.com', '0755888999', 'Str. Brasov 4', '2024-01-18', 0),
('Voinea', 'Raluca', 'raluca.v@yahoo.com', '0755999000', 'Str. Mures 8', '2024-01-19', 1),
('Zamfir', 'Ionut', 'ionut.zamfir@gmail.com', '0755000111', 'Str. Crisul 10', '2024-01-20', 1);

/* 4. GEN ) */
INSERT INTO GEN (nume_gen, subgen, id_angajat) VALUES 
('Hip-Hop', 'Rap', 4),           -- ID 1
('R&B', 'Soul', 5),              -- ID 2
('Pop', 'Mainstream', 3),        -- ID 3
('Rock', 'Classic Rock', 2),     -- ID 4
('Electronic', 'French House', 6),-- ID 5
('Reggae', 'Fusion', 7),         -- ID 6
('Alternative', 'Indie', 7),     -- ID 7
('Jazz', 'Fusion', 5),           -- ID 8
('Funk', 'Disco', 6),            -- ID 9
('Metal', 'Heavy Metal', 2),     -- ID 10
('K-Pop', 'Idol Pop', 18),       -- ID 11
('Latino', 'Reggaeton', 19),     -- ID 12
('Clasica', 'Simfonic', 5),      -- ID 13
('Soundtrack', 'Film Score', 5), -- ID 14
('Blues', 'Chicago Blues', 8),   -- ID 15
('Folk', 'Acoustic', 9),         -- ID 16
('Punk', 'Pop-Punk', 2),         -- ID 17
('Techno', 'Minimal', 6),        -- ID 18
('Trap', 'Drill', 9),            -- ID 19
('Gospel', 'Choir', 5),          -- ID 20
('Country', 'Outlaw Country', 8),-- ID 21
('Psychedelic', 'Prog Rock', 2), -- ID 22
('Opera', 'Tenor', 5),           -- ID 23
('Ambient', 'IDM', 6),           -- ID 24
('Grunge', '90s Rock', 2),       -- ID 25
('Garage Rock', 'Revival', 7),   -- ID 26
('Trap', 'Psychedelic Trap', 9), -- ID 27
('Pop-Folk', 'Singer-Songwriter', 3), -- ID 28
('Soul', 'Neo-Soul', 5),         -- ID 29
('Hard Rock', 'Glam', 2);        -- ID 30

/* 5. ARTIST ) */
INSERT INTO ARTIST (nume_scena, nume_real, prenume_real, tara_origine, data_nasterii, id_casa) VALUES 
('Jay-Z', 'Carter', 'Shawn', 'SUA', '1969-12-04', 1),              -- ID 1
('Kanye West', 'West', 'Kanye', 'SUA', '1977-06-08', 2),           -- ID 2
('Rihanna', 'Fenty', 'Robyn', 'Barbados', '1988-02-20', 1),        -- ID 3
('Eminem', 'Mathers', 'Marshall', 'SUA', '1972-10-17', 3),         -- ID 4
('The Fugees', NULL, NULL, 'SUA', '1992-01-01', 4),                -- ID 5
('Lauryn Hill', 'Hill', 'Lauryn', 'SUA', '1975-05-26', 4),         -- ID 6
('The Weeknd', 'Tesfaye', 'Abel', 'Canada', '1990-02-16', 5),      -- ID 7
('Daft Punk', NULL, NULL, 'Franta', '1993-01-01', 4),              -- ID 8
('Queen', NULL, NULL, 'UK', '1970-01-01', 6),                      -- ID 9
('David Bowie', 'Jones', 'David', 'UK', '1947-01-08', 7),          -- ID 10
('Beyoncé', 'Knowles', 'Beyoncé', 'SUA', '1981-09-04', 15),        -- ID 11
('Coldplay', NULL, NULL, 'UK', '1996-01-01', 16),                  -- ID 12
('BTS', NULL, NULL, 'Coreea de Sud', '2013-06-13', 14),            -- ID 13
('Kendrick Lamar', 'Duckworth', 'Kendrick', 'SUA', '1987-06-17', 18), -- ID 14
('Dua Lipa', 'Lipa', 'Dua', 'UK', '1995-08-22', 10),               -- ID 15
('Miles Davis', 'Davis', 'Miles', 'SUA', '1926-05-26', 12),        -- ID 16
('Nirvana', NULL, NULL, 'SUA', '1987-01-01', 13),                  -- ID 17
('Metallica', NULL, NULL, 'SUA', '1981-10-28', 20),                -- ID 18
('Bad Bunny', 'Ocasio', 'Benito', 'Puerto Rico', '1994-03-10', 19),-- ID 19
('Hans Zimmer', 'Zimmer', 'Hans', 'Germania', '1957-09-12', 4),    -- ID 20
('Johnny Cash', 'Cash', 'Johnny', 'SUA', '1932-02-26', 21),        -- ID 21 
('Pink Floyd', NULL, NULL, 'UK', '1965-01-01', 22),                -- ID 22 
('Amy Winehouse', 'Winehouse', 'Amy', 'UK', '1983-09-14', 23),     -- ID 23 
('Aphex Twin', 'James', 'Richard', 'Irlanda', '1971-08-18', 24),   -- ID 24 
('Ludwig van Beethoven', 'Beethoven', 'Ludwig', 'Germania', '1770-12-17', 25), -- ID 25 
('Pearl Jam', NULL, NULL, 'SUA', '1990-01-01', 26),                -- ID 26 
('The Ramones', NULL, NULL, 'SUA', '1974-01-01', 27),              -- ID 27 
('Travis Scott', 'Webster', 'Jacques', 'SUA', '1991-04-30', 28),   -- ID 28 
('Arctic Monkeys', NULL, NULL, 'UK', '2002-01-01', 29),            -- ID 29 
('Ed Sheeran', 'Sheeran', 'Edward', 'UK', '1991-02-17', 30);       -- ID 30 

/* 6. PRODUS_MUZICAL */
INSERT INTO PRODUS_MUZICAL (titlu_produs, tip_produs, format_disponibil, data_lansarii, pret_unitate, nr_piese) VALUES 
('Watch the Throne', 'Album', 'Vinil', '2011-08-08', 150.00, 12),      -- ID 1
('The Blueprint 3', 'Album', 'CD', '2009-09-08', 60.00, 15),           -- ID 2
('Good Girl Gone Bad', 'Album', 'CD', '2007-05-31', 55.00, 12),        -- ID 3
('Recovery', 'Album', 'CD', '2010-06-18', 60.00, 17),                  -- ID 4
('The Score', 'Album', 'Vinil', '1996-02-13', 120.00, 13),             -- ID 5
('The Miseducation of Lauryn Hill', 'Album', 'CD', '1998-08-25', 70.00, 16), -- ID 6
('Starboy', 'Album', 'Vinil', '2016-11-25', 140.00, 18),               -- ID 7
('Discovery', 'Album', 'Vinil', '2001-03-12', 130.00, 14),             -- ID 8
('Hot Space', 'Album', 'Vinil', '1982-05-21', 100.00, 11),             -- ID 9
('Heroes', 'Album', 'Vinil', '1977-10-14', 110.00, 10),                -- ID 10
('Lemonade', 'Album', 'CD', '2016-04-23', 80.00, 12),                  -- ID 11
('Music of the Spheres', 'Album', 'CD', '2021-10-15', 75.00, 12),      -- ID 12
('Map of the Soul: 7', 'Album', 'CD', '2020-02-21', 90.00, 20),        -- ID 13
('DAMN.', 'Album', 'Vinil', '2017-04-14', 135.00, 14),                 -- ID 14
('Future Nostalgia', 'Album', 'Vinil', '2020-03-27', 125.00, 11),      -- ID 15
('Kind of Blue', 'Album', 'Vinil', '1959-08-17', 200.00, 5),           -- ID 16
('Nevermind', 'Album', 'Caseta', '1991-09-24', 40.00, 12),             -- ID 17
('Master of Puppets', 'Album', 'CD', '1986-03-03', 55.00, 8),          -- ID 18
('Un Verano Sin Ti', 'Album', 'CD', '2022-05-06', 85.00, 23),          -- ID 19
('Inception OST', 'Soundtrack', 'Vinil', '2010-07-13', 160.00, 12),    -- ID 20
('At Folsom Prison', 'Album', 'Vinil', '1968-05-01', 180.00, 16),      -- ID 21 
('The Dark Side of the Moon', 'Album', 'Vinil', '1973-03-01', 200.00, 10), -- ID 22 
('Back to Black', 'Album', 'CD', '2006-10-27', 65.00, 11),             -- ID 23 
('Selected Ambient Works 85-92', 'Album', 'Vinil', '1992-11-09', 145.00, 13), -- ID 24 
('Symphony No. 9', 'Album', 'CD', '2000-01-01', 50.00, 4),             -- ID 25 
('Ten', 'Album', 'Caseta', '1991-08-27', 45.00, 11),                   -- ID 26 
('Ramones', 'Album', 'Vinil', '1976-04-23', 130.00, 14),               -- ID 27 
('Astroworld', 'Album', 'CD', '2018-08-03', 75.00, 17),                -- ID 28 
('AM', 'Album', 'Vinil', '2013-09-09', 110.00, 12),                    -- ID 29 
('Divide', 'Album', 'CD', '2017-03-03', 70.00, 16);                    -- ID 30 

RELAȚII COMPLEXE (MANY-TO-MANY)

/* 7. LANSARE_PRODUS_MUZICAL  */
INSERT INTO LANSARE_PRODUS_MUZICAL (id_artist, id_produs_muzical, rol_participare, data_inregistrare) VALUES 
(1, 1, 'Solist Principal', '2011-01-01'), (2, 1, 'Solist Principal', '2011-01-01'), 
(1, 2, 'Solist Principal', '2009-01-01'), (3, 2, 'Feat', '2009-05-01'), (2, 2, 'Feat', '2009-05-01'), 
(3, 3, 'Solist Principal', '2007-01-01'), (1, 3, 'Feat', '2007-02-01'), 
(4, 4, 'Solist Principal', '2010-01-01'), (3, 4, 'Feat', '2010-03-01'), 
(5, 5, 'Trupa', '1996-01-01'), (6, 5, 'Membru', '1996-01-01'), 
(6, 6, 'Solist Principal', '1998-01-01'), 
(7, 7, 'Solist Principal', '2016-01-01'), (8, 7, 'Feat', '2016-06-01'), (14, 7, 'Feat', '2016-06-01'), 
(8, 8, 'Trupa', '2001-01-01'), 
(9, 9, 'Trupa', '1982-01-01'), (10, 9, 'Feat', '1981-07-01'), 
(10, 10, 'Solist Principal', '1977-01-01'), 
(11, 11, 'Solist Principal', '2016-01-01'), (1, 11, 'Invitat', '2016-02-01'), (7, 11, 'Feat', '2016-02-01'), (14, 11, 'Feat', '2016-02-01'), 
(12, 12, 'Trupa', '2021-01-01'), (13, 12, 'Feat', '2021-05-01'), 
(13, 13, 'Trupa', '2020-01-01'),
(14, 14, 'Solist Principal', '2017-01-01'), (3, 14, 'Feat', '2017-02-01'), 
(15, 15, 'Solist Principal', '2020-01-01'),
(16, 16, 'Solist Principal', '1959-01-01'),
(17, 17, 'Trupa', '1991-01-01'),
(18, 18, 'Trupa', '1986-01-01'),
(19, 19, 'Solist Principal', '2022-01-01'),
(20, 20, 'Compozitor', '2010-01-01'),

(21, 21, 'Solist Principal', '1968-01-01'), 
(22, 22, 'Trupa', '1973-01-01'), 
(23, 23, 'Solist Principal', '2006-01-01'), 
(24, 24, 'Solist Principal', '1992-01-01'), 
(25, 25, 'Compozitor', '1824-01-01'), 
(26, 26, 'Trupa', '1991-01-01'), 
(27, 27, 'Trupa', '1976-01-01'), 
(28, 28, 'Solist Principal', '2018-01-01'), 
(7, 28, 'Feat (Skeletons)', '2018-01-01'), 
(29, 29, 'Trupa', '2013-01-01'), 
(30, 30, 'Solist Principal', '2017-01-01'), 
(11, 30, 'Feat (Perfect Duet)', '2017-09-01'); 


/* 8. PRODUS_GEN (Albume Multi-Gen) */
INSERT INTO PRODUS_GEN (id_gen, id_produs_muzical, gen_principal) VALUES 
(1, 1, 'Da'), (1, 2, 'Da'), (3, 2, 'Nu'), (3, 3, 'Da'), (2, 3, 'Nu'),
(1, 4, 'Da'), (1, 5, 'Da'), (6, 5, 'Nu'), (2, 5, 'Nu'),
(2, 6, 'Da'), (1, 6, 'Nu'), (2, 7, 'Da'), (5, 7, 'Nu'),
(5, 8, 'Da'), (9, 8, 'Nu'), (4, 9, 'Da'), (9, 9, 'Nu'),
(4, 10, 'Da'), (5, 10, 'Nu'), (2, 11, 'Da'), (3, 11, 'Nu'),
(3, 12, 'Da'), (4, 12, 'Nu'), (11, 13, 'Da'), (1, 13, 'Nu'),
(1, 14, 'Da'), (19, 14, 'Nu'), (3, 15, 'Da'), (9, 15, 'Nu'),
(8, 16, 'Da'), (4, 17, 'Da'), (7, 17, 'Nu'), (10, 18, 'Da'),
(12, 19, 'Da'), (3, 19, 'Nu'), (14, 20, 'Da'), (13, 20, 'Nu'),

/* At Folsom Prison */
(21, 21, 'Da'), (15, 21, 'Nu'), (16, 21, 'Nu'),
/* Dark Side of the Moon */
(22, 22, 'Da'), (4, 22, 'Nu'),
/* Back to Black */
(2, 23, 'Da'), (8, 23, 'Nu'), (29, 23, 'Nu'),
/* Selected Ambient Works */
(24, 24, 'Da'), (18, 24, 'Nu'), (5, 24, 'Nu'),
/* Symphony No 9 */
(13, 25, 'Da'),
/* Ten */
(25, 26, 'Da'), (4, 26, 'Nu'),
/* Ramones */
(17, 27, 'Da'), (4, 27, 'Nu'),
/* Astroworld */
(1, 28, 'Da'), (27, 28, 'Nu'), (22, 28, 'Nu'),
/* AM */
(7, 29, 'Da'), (26, 29, 'Nu'), (4, 29, 'Nu'),
/* Divide */
(3, 30, 'Da'), (16, 30, 'Nu'), (28, 30, 'Nu');


/* 9. COMANDA */
INSERT INTO COMANDA (id_client, data_comenzii, status_comanda, total_comanda, metoda_plata) VALUES 
(1, '2024-01-10', 'Livrata', 150.00, 'Card'),
(2, '2024-01-12', 'Livrata', 60.00, 'Ramburs'),
(3, '2024-01-15', 'Procesare', 115.00, 'Card'),
(4, '2024-02-01', 'Livrata', 120.00, 'Card'),
(5, '2024-02-05', 'Anulata', 0.00, 'Card'),
(6, '2024-02-10', 'Livrata', 270.00, 'Ramburs'),
(7, '2024-02-14', 'Livrata', 140.00, 'Card'),
(8, '2024-03-01', 'Pe drum', 130.00, 'Ramburs'),
(9, '2024-03-05', 'Livrata', 100.00, 'Card'),
(10, '2024-03-10', 'Noua', 110.00, 'Card'),
(11, '2024-03-12', 'Livrata', 80.00, 'Card'),
(12, '2024-03-15', 'Livrata', 75.00, 'Card'),
(13, '2024-03-20', 'Pe drum', 180.00, 'Ramburs'),
(14, '2024-04-01', 'Noua', 135.00, 'Card'),
(15, '2024-04-05', 'Livrata', 125.00, 'Card'),
(16, '2024-04-10', 'Livrata', 200.00, 'Card'),
(17, '2024-04-12', 'Procesare', 95.00, 'Ramburs'),
(18, '2024-04-15', 'Livrata', 55.00, 'Card'),
(19, '2024-04-20', 'Anulata', 0.00, 'Card'),
(20, '2024-04-25', 'Noua', 160.00, 'Ramburs'),
(1, '2024-05-01', 'Livrata', 180.00, 'Card'), -- Client fidel
(2, '2024-05-02', 'Pe drum', 200.00, 'Card'),
(3, '2024-05-05', 'Noua', 50.00, 'Ramburs'),
(5, '2024-05-10', 'Livrata', 145.00, 'Card'),
(8, '2024-05-12', 'Livrata', 65.00, 'Card'),
(10, '2024-05-15', 'Procesare', 75.00, 'Ramburs'),
(12, '2024-05-18', 'Livrata', 110.00, 'Card'),
(15, '2024-05-20', 'Noua', 70.00, 'Card'),
(18, '2024-05-25', 'Livrata', 130.00, 'Card'),
(20, '2024-05-28', 'Livrata', 45.00, 'Ramburs');

/* 10. DETALII_COMANDA */
INSERT INTO DETALII_COMANDA (id_comanda, id_produs_muzical, cantitate, pret_unitate_vanzare, subtotal_linie) VALUES 
(1, 1, 1, 150.00, 150.00), 
(2, 2, 1, 60.00, 60.00),   
(3, 2, 1, 60.00, 60.00), (3, 3, 1, 55.00, 55.00), 
(4, 5, 1, 120.00, 120.00), 
(6, 7, 1, 140.00, 140.00), (6, 8, 1, 130.00, 130.00), 
(7, 7, 1, 140.00, 140.00), 
(8, 8, 1, 130.00, 130.00), 
(9, 9, 1, 100.00, 100.00), 
(10, 10, 1, 110.00, 110.00), 
(11, 11, 1, 80.00, 80.00), 
(12, 12, 1, 75.00, 75.00), 
(13, 13, 2, 90.00, 180.00), 
(14, 14, 1, 135.00, 135.00), 
(15, 15, 1, 125.00, 125.00), 
(16, 16, 1, 200.00, 200.00), 
(17, 17, 1, 40.00, 40.00), (17, 18, 1, 55.00, 55.00), 
(18, 18, 1, 55.00, 55.00), 
(20, 20, 1, 160.00, 160.00),
(21, 21, 1, 180.00, 180.00), 
(22, 22, 1, 200.00, 200.00), 
(23, 25, 1, 50.00, 50.00),   
(24, 24, 1, 145.00, 145.00), 
(25, 23, 1, 65.00, 65.00),   
(26, 28, 1, 75.00, 75.00),  
(27, 29, 1, 110.00, 110.00), 
(28, 30, 1, 70.00, 70.00),   
(29, 27, 1, 130.00, 130.00),
(30, 26, 1, 45.00, 45.00);   
ALTER TABLE PRODUS_MUZICAL ADD COLUMN imagine_url VARCHAR(500);

ALTER TABLE CLIENT ADD COLUMN parola VARCHAR(255);

UPDATE PRODUS_MUZICAL SET imagine_url = 'https://i.scdn.co/image/ab67616d0000b273760d62d2948c278c0e7f7737' WHERE id_produs_muzical = 1;

CREATE OR REPLACE VIEW V_CLIENTI_NEWSLETTER AS
SELECT id_client, nume, prenume, email 
FROM CLIENT 
WHERE status_newsletter = 1;
use magazincd;
CREATE OR REPLACE VIEW V_TOP_GENURI AS
SELECT g.nume_gen, COUNT(pg.id_produs_muzical) as nr_produse
FROM GEN g
JOIN PRODUS_GEN pg ON g.id_gen = pg.id_gen
GROUP BY g.nume_gen
having nr_produse > 2;
INSERT INTO CLIENT (nume, prenume, email, telefon, adresa_livrare, status_newsletter, data_inregistrare, parola) 
VALUES ('Administrator', 'Sistem', 'admin@test.com', '0700000000', 'Sediul Central', 0, NOW(), 'admin123');
SELECT g.nume_gen, COUNT(pg.id_produs_muzical) as total 
FROM GEN g 
LEFT JOIN PRODUS_GEN pg ON g.id_gen = pg.id_gen 
GROUP BY g.id_gen 
HAVING total > 2;
USE magazinCD;
insert into Angajat (nume_angajat, prenume_angajat, functie, data_angajare) values ('Cojocaru','Ruxandra-Maria','Gunoier','2025-09-09');
insert into Client (nume, prenume ,email, telefon, adresa_livrare, status_newsletter, data_inregistrare, parola)
values ('Visan','Cristian-Andrei','visancristian@yahoo.com','0745552345', 'strada afumati','1','2026-01-01','visanpa55');
COMMIT;
select p.Titlu_Produs , a.Nume_Scena 
from produs_muzical p
join lansare_produs_muzical l on (l.id_produs_muzical=p.id_produs_muzical)
join artist a on (a.id_artist=l.id_artist);
select c.nume, co.total_comanda 
from client c
join comanda co on c.id_client=co.id_client
group by co.total_comanda, c.nume
having avg(co.total_comanda) > 50;
create or replace view v_vizulaizare as
select c.nume, co.total_comanda 
from client c
join comanda co on c.id_client=co.id_client
group by co.total_comanda, c.nume
having avg(co.total_comanda) > 50;
USE magazinCD;
alter table Angajat modify data_angajare date not null;
update comanda set status_comanda='Livrata'
where id_comanda=3;
delete from comanda where id_comanda=17;
insert into comanda (id_client, data_comenzii, status_comanda, total_comanda, metoda_plata)
values (17, '2022-09-09', 'Noua', 100, 'Card');
commit;
alter table casa_de_discuri modify constraint casa_de_discuri_chk_1 check (an_infiintare>1900)
alter table casa_de_discuri drop constraint casa_de_discuri_chk_1;
alter table casa_de_discuri add constraint casa_de_discuri_chk check (an_infiintare>1850);