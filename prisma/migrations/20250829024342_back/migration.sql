-- DropForeignKey
ALTER TABLE `asset` DROP FOREIGN KEY `fk_asset_company`;

-- DropForeignKey
ALTER TABLE `assetassignment` DROP FOREIGN KEY `fk_asset_area`;

-- DropForeignKey
ALTER TABLE `assetassignment` DROP FOREIGN KEY `fk_asset_employee`;

-- DropForeignKey
ALTER TABLE `assetassignment` DROP FOREIGN KEY `fk_asset_location`;
