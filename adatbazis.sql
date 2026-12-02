CREATE DATABASE IF NOT EXISTS `horgaszegyesulet`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_hungarian_ci;

USE `horgaszegyesulet`;

CREATE TABLE `tag` (
  `tag_id` INT NOT NULL AUTO_INCREMENT,
  `nev` VARCHAR(150) NOT NULL,
  `iranyitoszam` INT NOT NULL,
  `utca_hazszam` VARCHAR(150) NOT NULL,
  `email` VARCHAR(150) NOT NULL,
  `jelszo_hash` VARCHAR(255) NOT NULL,
  `szerepkor` ENUM('vendeg', 'tag', 'vezeto') NOT NULL DEFAULT 'vendeg',
  `regisztracio_datum` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`tag_id`),
  UNIQUE KEY `uk_tag_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `tag_szamlaszam` (
  `szamlaszam_id` INT NOT NULL AUTO_INCREMENT,
  `tag_id` INT NOT NULL,
  `szamlaszam` VARCHAR(34) NOT NULL,
  `megnevezes` VARCHAR(100) DEFAULT NULL,
  `alapertelmezett_e` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`szamlaszam_id`),
  KEY `fk_szamlaszam_tag_idx` (`tag_id`),
  CONSTRAINT `fk_szamlaszam_tag` FOREIGN KEY (`tag_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `dijak` (
  `dij_id` INT NOT NULL AUTO_INCREMENT,
  `tag_id` INT NOT NULL,
  `ev` YEAR NOT NULL,
  `eloirt_osszeg` DECIMAL(10, 2) NOT NULL,
  `befizetett_osszeg` DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
  `tulfizetes_visszakeres` TINYINT(1) NOT NULL DEFAULT 0,
  `modositva_datum` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`dij_id`),
  UNIQUE KEY `uk_dijak_tag_ev` (`tag_id`, `ev`),
  CONSTRAINT `fk_dijak_tag` FOREIGN KEY (`tag_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `tulfizetes_visszaterites` (
  `visszaterites_id` INT NOT NULL AUTO_INCREMENT,
  `dij_id` INT NOT NULL,
  `tag_id` INT NOT NULL,
  `szamlaszam_id` INT NOT NULL,
  `ugyintezo_tag_id` INT DEFAULT NULL,
  `kert_osszeg` DECIMAL(10, 2) NOT NULL,
  `visszafizetve` TINYINT(1) NOT NULL DEFAULT 0,
  `kervenyezve_datum` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `teljesitve_datum` DATETIME DEFAULT NULL,
  PRIMARY KEY (`visszaterites_id`),
  KEY `fk_visszaterites_dij_idx` (`dij_id`),
  KEY `fk_visszaterites_tag_idx` (`tag_id`),
  KEY `fk_visszaterites_szamlaszam_idx` (`szamlaszam_id`),
  KEY `fk_visszaterites_ugyintezo_idx` (`ugyintezo_tag_id`),
  CONSTRAINT `fk_visszaterites_dij` FOREIGN KEY (`dij_id`)
    REFERENCES `dijak` (`dij_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_visszaterites_tag` FOREIGN KEY (`tag_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_visszaterites_szamlaszam` FOREIGN KEY (`szamlaszam_id`)
    REFERENCES `tag_szamlaszam` (`szamlaszam_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_visszaterites_ugyintezo` FOREIGN KEY (`ugyintezo_tag_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `verseny` (
  `verseny_id` INT NOT NULL AUTO_INCREMENT,
  `letrehozo_id` INT NOT NULL,
  `cim` VARCHAR(150) NOT NULL,
  `idopont` DATETIME NOT NULL,
  `helyszin` VARCHAR(150) NOT NULL,
  `letszamkeret` INT NOT NULL,
  `nevezesi_feltetel` TEXT DEFAULT NULL,
  `leiras` TEXT DEFAULT NULL,
  `lezarult` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`verseny_id`),
  KEY `fk_verseny_letrehozo_idx` (`letrehozo_id`),
  CONSTRAINT `fk_verseny_letrehozo` FOREIGN KEY (`letrehozo_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `verseny_jelentkezes` (
  `jelentkezes_id` INT NOT NULL AUTO_INCREMENT,
  `verseny_id` INT NOT NULL,
  `tag_id` INT NOT NULL,
  `jelentkezes_datum` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `jelentkezett` TINYINT(1) NOT NULL DEFAULT 1,
  `megjelent` TINYINT(1) NOT NULL DEFAULT 0,
  `szektor` VARCHAR(20) DEFAULT NULL,
  `fogott_ossz_suly_kg` DECIMAL(6, 2) DEFAULT NULL,
  `legnagyobb_hal_kg` DECIMAL(6, 2) DEFAULT NULL,
  `helyezes` INT DEFAULT NULL,
  PRIMARY KEY (`jelentkezes_id`),
  UNIQUE KEY `uk_verseny_tag` (`verseny_id`, `tag_id`),
  KEY `fk_vjelentkezes_tag_idx` (`tag_id`),
  CONSTRAINT `fk_vjelentkezes_verseny` FOREIGN KEY (`verseny_id`)
    REFERENCES `verseny` (`verseny_id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_vjelentkezes_tag` FOREIGN KEY (`tag_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `tevekenyseg_tipusok` (
  `tipus_id` INT NOT NULL AUTO_INCREMENT,
  `tipus` VARCHAR(100) NOT NULL,
  PRIMARY KEY (`tipus_id`),
  UNIQUE KEY `uk_tevekenyseg_tipus` (`tipus`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `kozossegi_tevekenyseg` (
  `tevekenyseg_id` INT NOT NULL AUTO_INCREMENT,
  `letrehozo_id` INT NOT NULL,
  `tipus_id` INT NOT NULL,
  `cim` VARCHAR(150) NOT NULL,
  `idopont` DATETIME NOT NULL,
  `helyszin` VARCHAR(150) NOT NULL,
  `letszamkeret` INT NOT NULL,
  `leiras` TEXT DEFAULT NULL,
  `lezarult` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`tevekenyseg_id`),
  KEY `fk_tevekenyseg_letrehozo_idx` (`letrehozo_id`),
  KEY `fk_tevekenyseg_tipus_idx` (`tipus_id`),
  CONSTRAINT `fk_tevekenyseg_letrehozo` FOREIGN KEY (`letrehozo_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT `fk_tevekenyseg_tipus` FOREIGN KEY (`tipus_id`)
    REFERENCES `tevekenyseg_tipusok` (`tipus_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `tevekenyseg_jelentkezes` (
  `jelentkezes_id` INT NOT NULL AUTO_INCREMENT,
  `tevekenyseg_id` INT NOT NULL,
  `tag_id` INT NOT NULL,
  `jelentkezes_datum` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `jelentkezett` TINYINT(1) NOT NULL DEFAULT 1,
  `megjelent` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`jelentkezes_id`),
  UNIQUE KEY `uk_tevekenyseg_tag` (`tevekenyseg_id`, `tag_id`),
  KEY `fk_tjelentkezes_tag_idx` (`tag_id`),
  CONSTRAINT `fk_tjelentkezes_tevekenyseg` FOREIGN KEY (`tevekenyseg_id`)
    REFERENCES `kozossegi_tevekenyseg` (`tevekenyseg_id`)
    ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT `fk_tjelentkezes_tag` FOREIGN KEY (`tag_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `kozlemeny` (
  `kozlemeny_id` INT NOT NULL AUTO_INCREMENT,
  `szerzo_id` INT NOT NULL,
  `cim` VARCHAR(200) NOT NULL,
  `tartalom` TEXT NOT NULL,
  `kategoria` ENUM('Hir', 'Kozgyules', 'Telepites', 'Versenykiiras') NOT NULL DEFAULT 'Hir',
  `publikalas_datum` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `csak_tagoknak` TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`kozlemeny_id`),
  KEY `fk_kozlemeny_szerzo_idx` (`szerzo_id`),
  CONSTRAINT `fk_kozlemeny_szerzo` FOREIGN KEY (`szerzo_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;

CREATE TABLE `kozossegi_fogas` (
  `fogas_id` INT NOT NULL AUTO_INCREMENT,
  `tag_id` INT NOT NULL,
  `halfaj` VARCHAR(80) NOT NULL,
  `suly_kg` DECIMAL(5, 2) NOT NULL,
  `hossz_cm` INT DEFAULT NULL,
  `helyszin` VARCHAR(150) NOT NULL,
  `csali_modszer` VARCHAR(150) DEFAULT NULL,
  `kep_url` VARCHAR(255) DEFAULT NULL,
  `fogas_idopont` DATETIME NOT NULL,
  PRIMARY KEY (`fogas_id`),
  KEY `fk_fogas_tag_idx` (`tag_id`),
  CONSTRAINT `fk_fogas_tag` FOREIGN KEY (`tag_id`)
    REFERENCES `tag` (`tag_id`)
    ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_hungarian_ci;