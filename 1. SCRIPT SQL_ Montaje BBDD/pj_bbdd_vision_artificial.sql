DROP DATABASE IF EXISTS vision_artificial;

CREATE SCHEMA vision_artificial
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE vision_artificial;

CREATE TABLE IF NOT EXISTS `tipo` (
    `id_tipo` TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre`  VARCHAR(50) NOT NULL,
    PRIMARY KEY (`id_tipo`)
);

CREATE TABLE IF NOT EXISTS `marca` (
    `id_marca` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre`   VARCHAR(50) NOT NULL,
    PRIMARY KEY (`id_marca`)
);

CREATE TABLE IF NOT EXISTS `proveedor` (
    `id_proveedor` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre`       VARCHAR(50) NOT NULL,
    PRIMARY KEY (`id_proveedor`)
);

CREATE TABLE IF NOT EXISTS `cliente` (
    `id_cliente` SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre`     VARCHAR(50) NOT NULL,
    PRIMARY KEY (`id_cliente`)
);

CREATE TABLE IF NOT EXISTS `lote` (
    `id_lote` MEDIUMINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `codigo`  VARCHAR(100) NOT NULL,
    PRIMARY KEY (`id_lote`)
);

CREATE TABLE IF NOT EXISTS `subtipo` (
    `id_subtipo` TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `nombre`     VARCHAR(50) NOT NULL,
    `id_tipo`    TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (`id_subtipo`)
);

CREATE TABLE IF NOT EXISTS `producto` (
    `id_producto`     MEDIUMINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `t_id`            VARCHAR(50) NOT NULL,
    `id_tipo`         TINYINT UNSIGNED NOT NULL,
    `id_subtipo`      TINYINT UNSIGNED NOT NULL,
    `id_marca`        SMALLINT UNSIGNED NOT NULL,
    `id_proveedor`    SMALLINT UNSIGNED NOT NULL,
    `id_lote`         MEDIUMINT UNSIGNED NOT NULL,
    `coste_inicial`   DECIMAL(10,2) NULL,
    `tiempo_recogida` DATETIME NOT NULL,
    PRIMARY KEY (`id_producto`)
);

CREATE TABLE IF NOT EXISTS `venta` (
    `id_venta`     MEDIUMINT UNSIGNED NOT NULL AUTO_INCREMENT,
    `id_producto`  MEDIUMINT UNSIGNED NOT NULL,
    `id_cliente`   SMALLINT UNSIGNED NOT NULL,
    `precio_venta` DECIMAL(10,2) NULL,
    `tiempo_venta` DATETIME NULL,
    `peso`         DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (`id_venta`)
);

ALTER TABLE `subtipo`
    ADD CONSTRAINT `fk_subtipo_tipo`
    FOREIGN KEY (`id_tipo`) REFERENCES `tipo`(`id_tipo`);

ALTER TABLE `producto`
    ADD CONSTRAINT `fk_producto_tipo`
    FOREIGN KEY (`id_tipo`) REFERENCES `tipo`(`id_tipo`);

ALTER TABLE `producto`
    ADD CONSTRAINT `fk_producto_subtipo`
    FOREIGN KEY (`id_subtipo`) REFERENCES `subtipo`(`id_subtipo`);

ALTER TABLE `producto`
    ADD CONSTRAINT `fk_producto_marca`
    FOREIGN KEY (`id_marca`) REFERENCES `marca`(`id_marca`);

ALTER TABLE `producto`
    ADD CONSTRAINT `fk_producto_proveedor`
    FOREIGN KEY (`id_proveedor`) REFERENCES `proveedor`(`id_proveedor`);

ALTER TABLE `producto`
    ADD CONSTRAINT `fk_producto_lote`
    FOREIGN KEY (`id_lote`) REFERENCES `lote`(`id_lote`);

ALTER TABLE `venta`
    ADD CONSTRAINT `fk_venta_producto`
    FOREIGN KEY (`id_producto`) REFERENCES `producto`(`id_producto`);

ALTER TABLE `venta`
    ADD CONSTRAINT `fk_venta_cliente`
    FOREIGN KEY (`id_cliente`) REFERENCES `cliente`(`id_cliente`);

USE vision_artificial;
