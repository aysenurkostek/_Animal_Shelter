-- MySQL dump 10.13  Distrib 8.0.46, for macos15 (arm64)
--
-- Host: localhost    Database: animal_shelter
-- ------------------------------------------------------
-- Server version	9.7.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;
SET @MYSQLDUMP_TEMP_LOG_BIN = @@SESSION.SQL_LOG_BIN;
SET @@SESSION.SQL_LOG_BIN= 0;

--
-- GTID state at the beginning of the backup 
--

SET @@GLOBAL.GTID_PURGED=/*!80000 '+'*/ 'c04d9028-bf59-11f1-bff4-29647b3cbcfc:1-57';

--
-- Table structure for table `Adopter`
--

DROP TABLE IF EXISTS `Adopter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Adopter` (
  `adopter_id` int NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(120) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `address` varchar(200) DEFAULT NULL,
  `home_type` varchar(50) DEFAULT NULL,
  `experience` text,
  `user_id` int DEFAULT NULL,
  PRIMARY KEY (`adopter_id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `fk_adopter_user` FOREIGN KEY (`user_id`) REFERENCES `UserAccount` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Adopter`
--

LOCK TABLES `Adopter` WRITE;
/*!40000 ALTER TABLE `Adopter` DISABLE KEYS */;
INSERT INTO `Adopter` VALUES (1,'Ahmet Yilmaz','ahmet@example.com','05420000001','Istanbul','Apartment','Has a cat',NULL),(2,'Elif Demir','elif.demir@example.com','05420000002','Ankara','House','First time adopter',NULL),(3,'Burak Kaya','burak@example.com','05420000003','Izmir','Apartment','Has a dog',NULL),(4,'Zeynep Acar','zeynep.acar@example.com','05420000004','Bursa','House','Previous pet owner',NULL),(5,'Merve Yildiz','merve@example.com','05420000005','Antalya','Apartment','First time adopter',NULL),(6,'Emre Celik','emre@example.com','05420000006','Istanbul','House','Has a cat',NULL),(7,'Derya Sahin','derya@example.com','05420000007','Kocaeli','Apartment','Previous pet owner',NULL),(8,'Can Aksoy','can.aksoy@example.com','05420000008','Tekirdag','House','Has a dog',NULL),(9,'Selin Koc','selin.koc@example.com','05420000009','Edirne','Apartment','First time adopter',NULL),(10,'Ozan Aydin','ozan@example.com','05420000010','Sakarya','House','Previous pet owner',NULL),(11,'demo','theaysenr@gmail.com','5510721515','hjkfgkjhgl','Apartment','Yes',2);
/*!40000 ALTER TABLE `Adopter` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `AdoptionApplication`
--

DROP TABLE IF EXISTS `AdoptionApplication`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `AdoptionApplication` (
  `application_id` int NOT NULL,
  `animal_id` int NOT NULL,
  `adopter_id` int NOT NULL,
  `application_date` date NOT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'Pending',
  `decision_date` date DEFAULT NULL,
  PRIMARY KEY (`application_id`),
  KEY `animal_id` (`animal_id`),
  KEY `adopter_id` (`adopter_id`),
  CONSTRAINT `adoptionapplication_ibfk_1` FOREIGN KEY (`animal_id`) REFERENCES `Animal` (`animal_id`) ON DELETE RESTRICT,
  CONSTRAINT `adoptionapplication_ibfk_2` FOREIGN KEY (`adopter_id`) REFERENCES `Adopter` (`adopter_id`) ON DELETE RESTRICT,
  CONSTRAINT `adoptionapplication_chk_1` CHECK ((`status` in (_utf8mb4'Pending',_utf8mb4'Approved',_utf8mb4'Rejected'))),
  CONSTRAINT `adoptionapplication_chk_2` CHECK ((((`status` = _utf8mb4'Pending') and (`decision_date` is null)) or ((`status` in (_utf8mb4'Approved',_utf8mb4'Rejected')) and (`decision_date` is not null))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `AdoptionApplication`
--

LOCK TABLES `AdoptionApplication` WRITE;
/*!40000 ALTER TABLE `AdoptionApplication` DISABLE KEYS */;
INSERT INTO `AdoptionApplication` VALUES (1,1,1,'2026-04-01','Pending',NULL),(2,2,2,'2026-04-02','Pending',NULL),(3,3,3,'2026-04-03','Pending',NULL),(4,4,4,'2026-04-04','Pending',NULL),(5,5,5,'2026-04-05','Pending',NULL),(6,6,6,'2026-04-06','Pending',NULL),(7,7,7,'2026-04-07','Pending',NULL),(8,8,8,'2026-04-08','Pending',NULL),(9,9,9,'2026-04-09','Pending',NULL),(10,10,10,'2026-04-10','Rejected','2026-12-06'),(11,1,11,'2026-12-06','Approved','2026-12-06');
/*!40000 ALTER TABLE `AdoptionApplication` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Animal`
--

DROP TABLE IF EXISTS `Animal`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Animal` (
  `animal_id` int NOT NULL,
  `shelter_id` int NOT NULL,
  `name` varchar(80) NOT NULL,
  `species` varchar(40) NOT NULL,
  `breed` varchar(80) DEFAULT NULL,
  `sex` varchar(10) DEFAULT NULL,
  `date_of_birth` date DEFAULT NULL,
  `intake_date` date NOT NULL,
  `health_status` varchar(100) DEFAULT NULL,
  `adoption_status` varchar(20) NOT NULL,
  PRIMARY KEY (`animal_id`),
  KEY `shelter_id` (`shelter_id`),
  CONSTRAINT `animal_ibfk_1` FOREIGN KEY (`shelter_id`) REFERENCES `Shelter` (`shelter_id`) ON DELETE RESTRICT,
  CONSTRAINT `animal_chk_1` CHECK ((`sex` in (_utf8mb4'Male',_utf8mb4'Female'))),
  CONSTRAINT `animal_chk_2` CHECK ((`adoption_status` in (_utf8mb4'Available',_utf8mb4'Pending',_utf8mb4'Adopted',_utf8mb4'Under Treatment'))),
  CONSTRAINT `animal_chk_3` CHECK (((`date_of_birth` is null) or (`date_of_birth` <= `intake_date`)))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Animal`
--

LOCK TABLES `Animal` WRITE;
/*!40000 ALTER TABLE `Animal` DISABLE KEYS */;
INSERT INTO `Animal` VALUES (1,1,'Milo','Dog','Terrier','Male','2022-02-10','2026-01-10','Healthy','Adopted'),(2,2,'Luna','Cat','Tabby','Female','2023-03-12','2026-01-15','Healthy','Available'),(3,3,'Max','Dog','Mixed','Male','2021-05-20','2026-02-01','Healthy','Available'),(4,4,'Bella','Cat','Persian','Female','2022-07-08','2026-02-05','Healthy','Available'),(5,5,'Charlie','Dog','Golden Retriever','Male','2021-09-14','2026-02-10','Healthy','Available'),(6,6,'Daisy','Cat','British Shorthair','Female','2023-01-11','2026-02-15','Healthy','Available'),(7,7,'Rocky','Dog','German Shepherd','Male','2020-04-06','2026-03-01','Healthy','Available'),(8,8,'Coco','Cat','Siamese','Female','2022-11-22','2026-03-05','Healthy','Available'),(9,9,'Leo','Dog','Beagle','Male','2023-06-18','2026-03-10','Healthy','Available'),(10,10,'Mia','Cat','Mixed','Female','2023-08-09','2026-03-15','Healthy','Available'),(11,3,'tekno','Dog','pitbull','Male','2026-12-03','2026-12-04','Healthy','Available'),(12,1,'luna','Cat','mixed','Female','2025-10-03','2026-05-15','Healthy','Available');
/*!40000 ALTER TABLE `Animal` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `CareRecord`
--

DROP TABLE IF EXISTS `CareRecord`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `CareRecord` (
  `care_record_id` int NOT NULL,
  `animal_id` int NOT NULL,
  `staff_id` int NOT NULL,
  `care_date` date NOT NULL,
  `care_type` varchar(60) NOT NULL,
  `notes` text,
  PRIMARY KEY (`care_record_id`),
  KEY `animal_id` (`animal_id`),
  KEY `staff_id` (`staff_id`),
  CONSTRAINT `carerecord_ibfk_1` FOREIGN KEY (`animal_id`) REFERENCES `Animal` (`animal_id`) ON DELETE RESTRICT,
  CONSTRAINT `carerecord_ibfk_2` FOREIGN KEY (`staff_id`) REFERENCES `Staff` (`staff_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `CareRecord`
--

LOCK TABLES `CareRecord` WRITE;
/*!40000 ALTER TABLE `CareRecord` DISABLE KEYS */;
INSERT INTO `CareRecord` VALUES (1,1,1,'2026-04-22','Feeding','Morning feeding completed'),(2,2,2,'2026-04-22','Cleaning','Living area cleaned'),(3,3,4,'2026-04-23','Feeding','Food and water given'),(4,4,5,'2026-04-23','Grooming','Fur brushed'),(5,5,7,'2026-04-24','Feeding','Evening feeding completed'),(6,6,8,'2026-04-24','Cleaning','Litter box cleaned'),(7,7,10,'2026-04-25','Walking','Daily walk completed'),(8,8,1,'2026-04-25','Feeding','Food and water given'),(9,9,2,'2026-04-26','Cleaning','Living area cleaned'),(10,10,4,'2026-04-26','Grooming','Fur brushed'),(11,2,7,'2026-12-06','Feeding','');
/*!40000 ALTER TABLE `CareRecord` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Donation`
--

DROP TABLE IF EXISTS `Donation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Donation` (
  `donation_id` int NOT NULL,
  `shelter_id` int NOT NULL,
  `donor_name` varchar(100) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `donation_date` date NOT NULL,
  `payment_method` varchar(30) NOT NULL,
  PRIMARY KEY (`donation_id`),
  KEY `shelter_id` (`shelter_id`),
  CONSTRAINT `donation_ibfk_1` FOREIGN KEY (`shelter_id`) REFERENCES `Shelter` (`shelter_id`) ON DELETE RESTRICT,
  CONSTRAINT `donation_chk_1` CHECK ((`amount` > 0)),
  CONSTRAINT `donation_chk_2` CHECK ((`payment_method` in (_utf8mb4'Cash',_utf8mb4'Card',_utf8mb4'Bank Transfer')))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Donation`
--

LOCK TABLES `Donation` WRITE;
/*!40000 ALTER TABLE `Donation` DISABLE KEYS */;
INSERT INTO `Donation` VALUES (1,1,'Ahmet Yilmaz',500.00,'2026-05-01','Card'),(2,2,'Elif Demir',750.00,'2026-05-02','Cash'),(3,3,'Mehmet Kaya',1000.00,'2026-05-03','Bank Transfer'),(4,4,'Zeynep Acar',250.00,'2026-05-04','Card'),(5,5,'Merve Yildiz',600.00,'2026-05-05','Cash'),(6,6,'Emre Celik',1200.00,'2026-05-06','Bank Transfer'),(7,7,'Derya Sahin',450.00,'2026-05-07','Card'),(8,8,'Can Aksoy',800.00,'2026-05-08','Cash'),(9,9,'Selin Koc',950.00,'2026-05-09','Bank Transfer'),(10,10,'Ozan Aydin',700.00,'2026-05-10','Card'),(11,1,'New Donor',300.00,'2026-05-20','Card'),(12,3,'test donor',350.00,'2026-12-06','Cash');
/*!40000 ALTER TABLE `Donation` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `MedicalRecord`
--

DROP TABLE IF EXISTS `MedicalRecord`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `MedicalRecord` (
  `medical_record_id` int NOT NULL,
  `animal_id` int NOT NULL,
  `staff_id` int NOT NULL,
  `record_date` date NOT NULL,
  `diagnosis` varchar(150) DEFAULT NULL,
  `treatment` varchar(150) DEFAULT NULL,
  `vaccination_status` varchar(80) DEFAULT NULL,
  `notes` text,
  PRIMARY KEY (`medical_record_id`),
  KEY `animal_id` (`animal_id`),
  KEY `staff_id` (`staff_id`),
  CONSTRAINT `medicalrecord_ibfk_1` FOREIGN KEY (`animal_id`) REFERENCES `Animal` (`animal_id`) ON DELETE RESTRICT,
  CONSTRAINT `medicalrecord_ibfk_2` FOREIGN KEY (`staff_id`) REFERENCES `Staff` (`staff_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `MedicalRecord`
--

LOCK TABLES `MedicalRecord` WRITE;
/*!40000 ALTER TABLE `MedicalRecord` DISABLE KEYS */;
INSERT INTO `MedicalRecord` VALUES (1,1,3,'2026-04-12','Healthy','Routine check','Completed','No problems'),(2,2,6,'2026-04-13','Healthy','Routine check','Completed','Good condition'),(3,3,9,'2026-04-14','Skin allergy','Medication','Completed','Needs follow-up'),(4,4,3,'2026-04-15','Healthy','Routine check','Completed','No problems'),(5,5,6,'2026-04-16','Ear infection','Medication','Completed','Recovering'),(6,6,9,'2026-04-17','Healthy','Routine check','Completed','Good condition'),(7,7,3,'2026-04-18','Healthy','Routine check','Completed','No problems'),(8,8,6,'2026-04-19','Minor injury','Basic treatment','Completed','Recovering'),(9,9,9,'2026-04-20','Healthy','Routine check','Completed','Good condition'),(10,10,3,'2026-04-21','Healthy','Routine check','Completed','No problems'),(11,2,1,'2026-12-06','Healthy','General checkup','Vaccinated','Routine medical check');
/*!40000 ALTER TABLE `MedicalRecord` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Shelter`
--

DROP TABLE IF EXISTS `Shelter`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Shelter` (
  `shelter_id` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `address` varchar(200) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  PRIMARY KEY (`shelter_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Shelter`
--

LOCK TABLES `Shelter` WRITE;
/*!40000 ALTER TABLE `Shelter` DISABLE KEYS */;
INSERT INTO `Shelter` VALUES (1,'Happy Paws Shelter','Istanbul','02120000001'),(2,'Safe Animals Shelter','Ankara','03120000002'),(3,'Animal Friends Shelter','Izmir','02320000003'),(4,'Little Paws Shelter','Bursa','02240000004'),(5,'Hope Shelter','Antalya','02420000005'),(6,'Pet Care Center','Istanbul','02120000006'),(7,'New Life Shelter','Kocaeli','02620000007'),(8,'Animal Home','Tekirdag','02820000008'),(9,'Kind Hearts Shelter','Edirne','02840000009'),(10,'Safe Paws Shelter','Sakarya','02640000010');
/*!40000 ALTER TABLE `Shelter` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `shelteraveragedonation`
--

DROP TABLE IF EXISTS `shelteraveragedonation`;
/*!50001 DROP VIEW IF EXISTS `shelteraveragedonation`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `shelteraveragedonation` AS SELECT 
 1 AS `shelter_name`,
 1 AS `average_donation`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `shelterstaffview`
--

DROP TABLE IF EXISTS `shelterstaffview`;
/*!50001 DROP VIEW IF EXISTS `shelterstaffview`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `shelterstaffview` AS SELECT 
 1 AS `shelter_name`,
 1 AS `staff_name`,
 1 AS `role`*/;
SET character_set_client = @saved_cs_client;

--
-- Table structure for table `Staff`
--

DROP TABLE IF EXISTS `Staff`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `Staff` (
  `staff_id` int NOT NULL,
  `shelter_id` int NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `role` varchar(50) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `email` varchar(120) NOT NULL,
  PRIMARY KEY (`staff_id`),
  UNIQUE KEY `email` (`email`),
  KEY `shelter_id` (`shelter_id`),
  CONSTRAINT `staff_ibfk_1` FOREIGN KEY (`shelter_id`) REFERENCES `Shelter` (`shelter_id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Staff`
--

LOCK TABLES `Staff` WRITE;
/*!40000 ALTER TABLE `Staff` DISABLE KEYS */;
INSERT INTO `Staff` VALUES (1,1,'Ali Yilmaz','Caretaker','05320000001','ali@example.com'),(2,2,'Ayse Demir','Caretaker','05320000002','ayse@example.com'),(3,3,'Mehmet Kaya','Veterinarian','05320000003','mehmet@example.com'),(4,4,'Zeynep Arslan','Caretaker','05320000004','zeynep@example.com'),(5,5,'Can Aydin','Caretaker','05320000005','can@example.com'),(6,6,'Elif Celik','Veterinarian','05320000006','elif@example.com'),(7,7,'Ece Yildiz','Caretaker','05320000007','ece@example.com'),(8,8,'Mert Sahin','Caretaker','05320000008','mert@example.com'),(9,9,'Deniz Koc','Veterinarian','05320000009','deniz@example.com'),(10,10,'Selin Aksoy','Caretaker','05320000010','selin@example.com');
/*!40000 ALTER TABLE `Staff` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `UserAccount`
--

DROP TABLE IF EXISTS `UserAccount`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `UserAccount` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(80) NOT NULL,
  `password_hash` varchar(512) NOT NULL,
  `role` enum('admin','staff','adopter') NOT NULL DEFAULT 'staff',
  `is_active` tinyint(1) NOT NULL DEFAULT '1',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `full_name` varchar(120) DEFAULT NULL,
  `email` varchar(190) DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `username` (`username`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `UserAccount`
--

LOCK TABLES `UserAccount` WRITE;
/*!40000 ALTER TABLE `UserAccount` DISABLE KEYS */;
INSERT INTO `UserAccount` VALUES (1,'adanur','scrypt:32768:8:1$zWUwUfIdKIdr9l4o$d2d5dd5ec400efb2c04ef173a9370a2f8a4b86f1f291aa3e4ba4f5c19817ead6c0c02f7276837904eebc1d902b140e16a65e51970ead43d0da5e4e3165f29adb','admin',1,'2026-12-06 02:15:30',NULL,NULL),(2,'name','scrypt:32768:8:1$biw1ThWanrhrJOIw$a7a7ca84054036427a865f03da7bc671884af2a5be5342403814e6827e6582acbf637f6b460efa58e254f333181b20fee8117646dab4e1c21ba93b9fc1a7f19e','adopter',1,'2026-12-06 03:08:24','demo','theaysenr@gmail.com');
/*!40000 ALTER TABLE `UserAccount` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Final view structure for view `shelteraveragedonation`
--

/*!50001 DROP VIEW IF EXISTS `shelteraveragedonation`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `shelteraveragedonation` AS select `shelter`.`name` AS `shelter_name`,avg(`donation`.`amount`) AS `average_donation` from (`shelter` left join `donation` on((`donation`.`shelter_id` = `shelter`.`shelter_id`))) group by `shelter`.`shelter_id`,`shelter`.`name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `shelterstaffview`
--

/*!50001 DROP VIEW IF EXISTS `shelterstaffview`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `shelterstaffview` AS select `shelter`.`name` AS `shelter_name`,`staff`.`full_name` AS `staff_name`,`staff`.`role` AS `role` from (`shelter` left join `staff` on((`shelter`.`shelter_id` = `staff`.`shelter_id`))) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
SET @@SESSION.SQL_LOG_BIN = @MYSQLDUMP_TEMP_LOG_BIN;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-07  1:07:36
