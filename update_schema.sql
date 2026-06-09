-- update_schema.sql
-- Run this script in your database to apply the necessary changes

-- 1. Add age and birth_place to teachers
ALTER TABLE `teachers`
ADD COLUMN IF NOT EXISTS `age` INT DEFAULT NULL,
ADD COLUMN IF NOT EXISTS `birth_place` VARCHAR(100) DEFAULT NULL;

-- 2. Create absences table if it doesn't exist
CREATE TABLE IF NOT EXISTS `absences` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `student_id` int(11) DEFAULT NULL,
  `module_id` int(11) DEFAULT NULL,
  `date` varchar(20) NOT NULL,
  `justified` tinyint(1) DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `student_id` (`student_id`),
  KEY `module_id` (`module_id`),
  CONSTRAINT `absences_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE,
  CONSTRAINT `absences_ibfk_2` FOREIGN KEY (`module_id`) REFERENCES `modules` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
