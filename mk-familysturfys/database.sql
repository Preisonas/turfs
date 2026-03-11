CREATE TABLE IF NOT EXISTS `mk_families` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `owner` varchar(50) NOT NULL,
  `logo` text DEFAULT NULL,
  `color` varchar(7) DEFAULT '#FF3B3B',
  `balance` int(11) DEFAULT 0,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mk_families_members` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `family_id` int(11) NOT NULL,
  `identifier` varchar(50) NOT NULL,
  `rank` varchar(50) DEFAULT 'member',
  PRIMARY KEY (`id`),
  KEY `family_id` (`family_id`),
  KEY `identifier` (`identifier`),
  CONSTRAINT `mk_families_members_ibfk_1` FOREIGN KEY (`family_id`) REFERENCES `mk_families` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `turf_data` (
  `turf_id` int(11) NOT NULL,
  `owner_family` int(11) DEFAULT NULL,
  `defends_left` int(11) DEFAULT 15,
  `last_reset` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`turf_id`),
  KEY `owner_family` (`owner_family`),
  CONSTRAINT `turf_data_ibfk_1` FOREIGN KEY (`owner_family`) REFERENCES `mk_families` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `family_turf_stats` (
  `family_id` int(11) NOT NULL,
  `attacks_left` int(11) DEFAULT 10,
  `last_reset` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`family_id`),
  CONSTRAINT `family_turf_stats_ibfk_1` FOREIGN KEY (`family_id`) REFERENCES `mk_families` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `turf_settings` (
  `id` int(11) NOT NULL DEFAULT 1,
  `last_reset` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT IGNORE INTO `turf_settings` (`id`, `last_reset`) VALUES (1, CURRENT_TIMESTAMP);

ALTER TABLE `mk_families_members` 
ADD COLUMN IF NOT EXISTS `family_id` int(11) NOT NULL AFTER `id`,
ADD INDEX IF NOT EXISTS `family_id` (`family_id`);

UPDATE `mk_families_members` SET `family_id` = `familyid` WHERE `family_id` IS NULL AND `familyid` IS NOT NULL;
UPDATE `mk_families_members` SET `family_id` = `familyId` WHERE `family_id` IS NULL AND `familyId` IS NOT NULL;