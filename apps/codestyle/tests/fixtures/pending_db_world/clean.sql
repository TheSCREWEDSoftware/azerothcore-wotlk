-- Fixture for apps/codestyle/codestyle-sql.py: a file that passes every check without a warning.
SET @ENTRY := 9001;

DELETE FROM `command` WHERE `name` IN ('fixture one', 'fixture two');
INSERT INTO `command` (`name`, `security`, `help`) VALUES
('fixture one', 0, 'Syntax: .fixture one; it DELETEs nothing -- really'),
('fixture two', 0, 'Syntax: .fixture two');

-- Set one bit and keep the others
UPDATE `creature_template` SET `flags_extra` = `flags_extra` | 2 WHERE `entry` = @ENTRY;

-- Both id and guid on a spawn
DELETE FROM `creature` WHERE `guid` = 9001 AND `id` = @ENTRY;

DROP TABLE IF EXISTS `codestyle_fixture`;
CREATE TABLE `codestyle_fixture` (
  `id` INT UNSIGNED NOT NULL,
  `enabled` TINYINT UNSIGNED NOT NULL DEFAULT 0,
  `label` VARCHAR(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
